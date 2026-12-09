"""Replay a captured FlyDSL pingpong launch (capture.py) from a process that loads only torch and HIP: no AITER,
FlyDSL or Triton, so rocprofv3 (counters, ATT thread trace) can run on it, and so an asm kernel with the same
arguments can be dropped in (--hsaco).

The inputs are rebuilt with test_fp8_pingpong.inputs (same seed), the plan (work_info) and descales come from the
capture, the kernarg buffer is packed from the code object's metadata (explicit args in kernel order, hidden args
from the launch geometry). Checks pmax / psum / pout against the capture, then times --iters launches.

    python3 replay.py DIR [--iters 20] [--hsaco other.hsaco] [--no-check]
"""

import argparse
import ctypes
import json
import os
import statistics
import struct
import sys

import torch

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from test_fp8_pingpong import inputs  # noqa: E402  (torch only)


def hip():
    torch.zeros(1, device="cuda")
    lib = None
    with open("/proc/self/maps") as f:
        for line in f:
            if "libamdhip64.so" in line:
                lib = ctypes.CDLL(line.split()[-1])
                break
    lib = lib or ctypes.CDLL("libamdhip64.so")
    lib.hipModuleLaunchKernel.argtypes = [ctypes.c_void_p] + [ctypes.c_uint] * 7 + [ctypes.c_void_p] * 3
    lib.hipGetErrorString.restype = ctypes.c_char_p
    return lib


def check(h, err, what):
    if err:
        raise RuntimeError(f"{what}: hip error {err} {h.hipGetErrorString(err).decode()}")


def pack(meta, values):
    """kernarg bytes: explicit args take `values` (kernel order: int = pointer or scalar), hidden ones the geometry."""
    k = meta["kernel"]
    size = int(k["kernarg_segment_size"])
    buf = bytearray(size)
    gx, gy, gz = meta["grid"]
    bx, by, bz = meta["block"]
    hidden = {
        "hidden_block_count_x": gx, "hidden_block_count_y": gy, "hidden_block_count_z": gz,
        "hidden_group_size_x": bx, "hidden_group_size_y": by, "hidden_group_size_z": bz,
        "hidden_grid_dims": 3 if gz > 1 else 2 if gy > 1 else 1,
    }
    vi = 0
    for arg in k["args"]:
        off, sz, kind = int(arg["offset"]), int(arg["size"]), arg["value_kind"]
        if kind.startswith("hidden_"):
            v = hidden.get(kind, 0)
        else:
            v = values[vi]
            vi += 1
        if isinstance(v, float):
            buf[off:off + sz] = struct.pack("<f", v) if sz == 4 else struct.pack("<d", v)
        else:
            buf[off:off + sz] = int(v).to_bytes(sz, "little", signed=False)
    assert vi == len(values), f"metadata has {vi} explicit args, capture gives {len(values)}"
    return bytes(buf)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir")
    ap.add_argument("--iters", type=int, default=20)
    ap.add_argument("--hsaco", default=None)
    ap.add_argument("--no-check", action="store_true")
    ap.add_argument("--ref-hsaco", default=None,
                    help="compare against this code object run on the same inputs instead of the capture's outputs "
                         "(exact identity checks in an image whose torch rebuilds the inputs slightly differently)")
    a = ap.parse_args()
    meta = json.load(open(os.path.join(a.dir, "meta.json")))
    plan = torch.load(os.path.join(a.dir, "plan.pt"))
    expect = torch.load(os.path.join(a.dir, "expect.pt"))
    cap = meta["capture"]
    kv = torch.float8_e4m3fn if cap["kv"] == "fp8" else torch.bfloat16
    x = inputs(cap["ctx"], cap["c"], kv_dtype=kv)
    wi = plan["work_info"].cuda()
    outs = {n: torch.zeros_like(expect[n], device="cuda") for n in ("pmax", "psum", "pout")}
    sc = meta["scalars"]
    launch = {0: outs["pmax"], 1: outs["psum"], 2: outs["pout"], 3: x["q"], 4: x["k"], 5: x["v"],
              6: x["block_table"], 7: 0, 8: sc["max_blocks_per_seq"], 9: sc["num_kv_heads"],
              10: sc["stride_q_row"], 11: sc["stride_q_head"], 12: wi, 13: sc["work_capacity"], 14: wi}
    for i, n in ((15, "k_descale"), (16, "v_descale")):
        if n in plan:
            launch[i] = plan[n].cuda()
    values = [(launch[i].data_ptr() if torch.is_tensor(launch[i]) else launch[i]) for i in meta["kernel_order"]]
    karg = pack(meta, values)
    h = hip()
    name = meta["kernel"]["name"]
    keep = []

    def load(path):
        image = open(path, "rb").read()
        img = ctypes.create_string_buffer(image, len(image))
        mod, f = ctypes.c_void_p(), ctypes.c_void_p()
        check(h, h.hipModuleLoadData(ctypes.byref(mod), img), "hipModuleLoadData")
        check(h, h.hipModuleGetFunction(ctypes.byref(f), mod, name.encode()), f"hipModuleGetFunction {name}")
        keep.append((img, mod))
        return f

    fn = load(a.hsaco or os.path.join(a.dir, "kernel.hsaco"))
    kbuf = ctypes.create_string_buffer(karg, len(karg))
    ksize = ctypes.c_size_t(len(karg))
    extra = (ctypes.c_void_p * 5)(1, ctypes.cast(kbuf, ctypes.c_void_p), 2,
                                  ctypes.cast(ctypes.pointer(ksize), ctypes.c_void_p), 3)
    gx, gy, gz = meta["grid"]
    bx, by, bz = meta["block"]
    stream = torch.cuda.current_stream().cuda_stream

    def launch_once(f=None):
        check(h, h.hipModuleLaunchKernel(f or fn, gx, gy, gz, bx, by, bz, 0, stream, None, extra), "launch")

    if a.ref_hsaco:
        launch_once(load(a.ref_hsaco))
        torch.cuda.synchronize()
        expect = {n: outs[n].cpu().clone() for n in ("pmax", "psum", "pout")}
        for n in outs:
            outs[n].zero_()
    launch_once()
    torch.cuda.synchronize()
    ok = True
    if not a.no_check:
        for n in ("pmax", "psum", "pout"):
            d = (outs[n].float().cpu() - expect[n].float()).abs()
            d = d[torch.isfinite(d)]
            m = d.max().item() if d.numel() else 0.0
            print(f"check {n}: max abs diff {m:.3e} over {expect[n].numel()} values", flush=True)
            ok &= m == 0.0
    ts = []
    for _ in range(a.iters):
        e0, e1 = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
        e0.record()
        launch_once()
        e1.record()
        e1.synchronize()
        ts.append(e0.elapsed_time(e1))
    print(f"replay {name} grid {meta['grid']} block {meta['block']}: median {statistics.median(ts):.3f} ms "
          f"(min {min(ts):.3f}); outputs {'IDENTICAL' if ok else 'DIFFER'}", flush=True)
    sys.exit(0 if ok or a.no_check else 1)


if __name__ == "__main__":
    main()
