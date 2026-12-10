"""Replay a launch captured by capture_any.py from a process that loads only torch and HIP (rocprofv3 / ATT work
here, FlyDSL / Triton not loaded). Rebuilds every captured tensor from before.pt, relocates the argument words that
pointed into them, launches with kernelParams (the runtime fills the hidden arguments), checks the changed tensors
against after.pt bit for bit, and times --iters launches (the changed tensors are restored before each one, outside
the timed region).

    python3 replay_any.py DIR [--iters 20] [--hsaco other.hsaco] [--no-check] [--no-restore]
"""

import argparse
import ctypes
import json
import os
import statistics
import sys

import torch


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


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir")
    ap.add_argument("--iters", type=int, default=20)
    ap.add_argument("--hsaco", default=None)
    ap.add_argument("--no-check", action="store_true")
    ap.add_argument("--save", default=None, help="save the changed tensors after the first launch (torch.save)")
    ap.add_argument("--no-restore", action="store_true", help="do not restore the changed tensors between launches")
    a = ap.parse_args()
    meta = json.load(open(os.path.join(a.dir, "meta.json")))
    before = torch.load(os.path.join(a.dir, "before.pt"))
    after = torch.load(os.path.join(a.dir, "after.pt"))
    dev = [t.cuda() for t in before]
    pristine = {i: dev[i].clone() for i in after}
    params = [bytearray(bytes.fromhex(p)) for p in meta["params"]]
    for r in meta["relocs"]:
        v = dev[r["tensor"]].data_ptr() + r["delta"]
        params[r["param"]][r["byte"]:r["byte"] + 8] = v.to_bytes(8, "little")
    bufs = [ctypes.create_string_buffer(bytes(p), max(len(p), 1)) for p in params]
    kp = (ctypes.c_void_p * max(len(bufs), 1))(*[ctypes.cast(b, ctypes.c_void_p) for b in bufs])
    h = hip()
    name = meta["name"]
    image = open(a.hsaco or os.path.join(a.dir, "kernel.hsaco"), "rb").read()
    img = ctypes.create_string_buffer(image, len(image))
    mod, fn = ctypes.c_void_p(), ctypes.c_void_p()
    check(h, h.hipModuleLoadData(ctypes.byref(mod), img), "hipModuleLoadData")
    check(h, h.hipModuleGetFunction(ctypes.byref(fn), mod, name.encode()), f"hipModuleGetFunction {name}")
    gx, gy, gz = meta["grid"]
    bx, by, bz = meta["block"]
    stream = torch.cuda.current_stream().cuda_stream

    def launch_once():
        check(h, h.hipModuleLaunchKernel(fn, gx, gy, gz, bx, by, bz, meta["shmem"], stream, kp, None), "launch")

    def restore():
        for i, t in pristine.items():
            dev[i].copy_(t)

    launch_once()
    torch.cuda.synchronize()
    if a.save:
        torch.save({i: dev[i].cpu() for i in after}, a.save)
    ok = True
    if not a.no_check:
        for i, exp in after.items():
            got = dev[i].cpu()
            gb, eb = got.reshape(-1).contiguous().view(torch.uint8), exp.reshape(-1).contiguous().view(torch.uint8)
            same = torch.equal(gb, eb)
            if not same:
                g, e = got.float(), exp.float()
                fin = torch.isfinite(e)
                d = (g[fin] - e[fin]).abs().max().item() if fin.any() else float("nan")
                rel = ((g[fin] - e[fin]).norm() / e[fin].norm().clamp_min(1e-30)).item() if fin.any() else float("nan")
                print(f"check tensor {i} {list(exp.shape)} {exp.dtype}: DIFFERS (max abs diff {d:.3e}, rel L2 "
                      f"{rel:.4f}, max |expected| {e[fin].abs().max().item() if fin.any() else 0:.3e}, "
                      f"{(gb != eb).sum().item()} bytes, nonfinite got {int((~torch.isfinite(g)).sum())})", flush=True)
            ok &= same
    ts = []
    for _ in range(a.iters):
        if not a.no_restore:
            restore()
        e0, e1 = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
        e0.record()
        launch_once()
        e1.record()
        e1.synchronize()
        ts.append(e0.elapsed_time(e1))
    print(f"replay {name[:90]} grid {meta['grid']} block {meta['block']}: median {statistics.median(ts):.3f} ms "
          f"(min {min(ts):.3f}); outputs {'IDENTICAL' if ok else 'DIFFER'} ({len(after)} changed tensors)", flush=True)
    sys.exit(0 if ok or a.no_check else 1)


if __name__ == "__main__":
    main()
