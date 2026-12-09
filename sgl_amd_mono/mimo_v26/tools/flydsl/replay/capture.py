"""Capture one FlyDSL MiMo attention launch (the planned uniform pingpong kernel) for a HIP-only replay.

Runs in the image with AITER (+ flydsl/dev.patch). Calls the FlyDSL route once on test_fp8_pingpong.inputs(ctx, c,
...) with AITER's ptr_arg / _run_compiled wrapped to record the pingpong launch arguments, then:
  kernel.hsaco   the AMDGPU code object, cut out of the AOT cache object written for this kernel
  meta.json      kernel name, kernarg layout (llvm-readelf --notes), launch geometry, scalar args, input recipe
  plan.pt        the plan's work_info (written by the planner kernel; the pingpong kernel reads it)
  expect.pt      pmax / psum / pout after the call (the replay must reproduce them exactly)

    python3 capture.py --out DIR --ctx 1000000 --c 16 [--kv fp8|bf16] [--qk8]
"""

import argparse
import glob
import json
import os
import re
import subprocess
import sys

import torch

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))

# kernel parameter order of pa_decode_pingpong_kernel (planned launch), as launch-argument indices: the launcher
# takes (pmax, psum, pout, q, k, v, bt, out, max_blocks, num_kv_heads, stride_q_row, stride_q_head, work_info,
# capacity, query_map[, k_descale, v_descale]) and calls the kernel without num_kv_heads (grid y) and with out after
# query_map
KERNEL_ORDER = [0, 1, 2, 3, 4, 5, 6, 8, 10, 11, 12, 13, 14, 7]
NAMES = ["pmax", "psum", "pout", "q", "k", "v", "block_table", "out", "max_blocks_per_seq", "num_kv_heads",
         "stride_q_row", "stride_q_head", "work_info", "work_capacity", "query_map", "k_descale", "v_descale"]


def amdgpu_elfs(blob: bytes):
    """Embedded AMDGPU ELF objects (e_machine 0xE0) in a host object file: (offset, bytes)."""
    out = []
    for m in re.finditer(rb"\x7fELF\x02\x01", blob):
        o = m.start()
        if int.from_bytes(blob[o + 18:o + 20], "little") != 0xE0:
            continue
        shoff = int.from_bytes(blob[o + 40:o + 48], "little")
        shentsize = int.from_bytes(blob[o + 58:o + 60], "little")
        shnum = int.from_bytes(blob[o + 60:o + 62], "little")
        end = shoff + shentsize * shnum
        out.append((o, blob[o:o + end]))
    return out


def llvm_tool(name):
    for d in ["/opt/rocm/llvm/bin", *glob.glob("/opt/venv/lib/python3*/site-packages/_rocm_sdk_*/lib/llvm/bin"),
              *glob.glob("/opt/rocm*/llvm/bin")]:
        p = os.path.join(d, name)
        if os.path.exists(p):
            return p
    return name


def kernarg_layout(hsaco_path):
    """The code object's AMDGPU metadata (llvm-readelf --notes prints it as YAML between '---' and '...')."""
    import textwrap

    import yaml

    txt = subprocess.run([llvm_tool("llvm-readelf"), "--notes", hsaco_path], capture_output=True, text=True).stdout
    lines = txt.splitlines()
    i = next(n for n, l in enumerate(lines) if l.strip() == "---")
    j = next(n for n in range(i + 1, len(lines)) if lines[n].strip() == "...")
    doc = yaml.safe_load(textwrap.dedent("\n".join(lines[i + 1:j])))
    k = doc["amdhsa.kernels"][0]
    kern = {key.lstrip("."): v for key, v in k.items() if key != ".args"}
    kern["args"] = [{key.lstrip("."): v for key, v in arg.items()} for arg in k[".args"]]
    return kern, txt


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--ctx", type=int, default=1_000_000)
    ap.add_argument("--c", type=int, default=16)
    ap.add_argument("--kv", default="fp8")
    ap.add_argument("--qk8", action="store_true")
    ap.add_argument("--pv-mx", action="store_true")
    ap.add_argument("--pv", default=None, help="AITER_FLYDSL_FP8_PV value (overrides --pv-mx), e.g. 2")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    os.environ["AITER_FLYDSL_FP8_QK"] = "1" if a.qk8 else "0"
    os.environ["AITER_FLYDSL_FP8_PV"] = a.pv if a.pv is not None else ("1" if a.pv_mx else "0")
    import aiter.ops.flydsl.kernels.tensor_shim as ts
    from test_fp8_pingpong import flydsl, inputs

    ptrs, launches = {}, []
    orig_ptr, orig_run = ts.ptr_arg, ts._run_compiled

    def ptr_arg(t, dtype=None):
        r = orig_ptr(t, dtype)
        ptrs[id(r)] = t
        return r

    def run(exe, *args, **kw):
        launches.append((getattr(exe, "__name__", repr(exe)), [ptrs.get(id(x), x) for x in args]))
        return orig_run(exe, *args, **kw)

    ts.ptr_arg, ts._run_compiled = ptr_arg, run
    aot = sorted(glob.glob("/sgl-workspace/aiter/aiter/jit/flydsl_cache/aot/*/pa_decode_pingpong/*.o"))
    before = {p: os.path.getmtime(p) for p in aot}
    kv = torch.float8_e4m3fn if a.kv == "fp8" else torch.bfloat16
    x = inputs(a.ctx, a.c, kv_dtype=kv)
    flydsl(x)
    torch.cuda.synchronize()
    ts.ptr_arg, ts._run_compiled = orig_ptr, orig_run
    pp = [(n, args) for n, args in launches if len(args) >= 16 and torch.is_tensor(args[12])]
    print("launches:", [n for n, _ in launches], flush=True)
    assert pp, "no pingpong-like launch captured"
    name, args = pp[0]
    after = sorted(glob.glob("/sgl-workspace/aiter/aiter/jit/flydsl_cache/aot/*/pa_decode_pingpong/*.o"))
    new = [p for p in after if p not in before or os.path.getmtime(p) != before[p]]
    cands = new or sorted(after, key=os.path.getmtime)[-1:]
    elfs = []
    for p in cands:
        for off, e in amdgpu_elfs(open(p, "rb").read()):
            elfs.append((p, off, e))
    assert elfs, f"no AMDGPU ELF in {cands}"
    src, off, hsaco = elfs[-1]
    hp = os.path.join(a.out, "kernel.hsaco")
    open(hp, "wb").write(hsaco)
    kern, notes = kernarg_layout(hp)
    open(os.path.join(a.out, "notes.txt"), "w").write(notes)
    scalars, tens = {}, {}
    for i, v in enumerate(args[:-1]):  # last: stream
        n = NAMES[i] if i < len(NAMES) else f"arg{i}"
        if torch.is_tensor(v):
            tens[n] = {"dtype": str(v.dtype), "shape": list(v.shape), "numel": v.numel()}
        elif isinstance(v, int):
            scalars[n] = v
        else:
            scalars[n] = None  # a null pointer (unread out)
    capacity = scalars["work_capacity"]
    order = KERNEL_ORDER + ([15, 16] if len(args) - 1 > 15 else [])  # fp8: k_descale, v_descale last
    meta = {"capture": vars(a), "launch": name, "aot_object": src, "elf_offset": off, "kernel": kern,
            "scalars": scalars, "tensors": tens, "kernel_order": order, "names": NAMES,
            "pair": "_pair" in kern.get("name", kern.get("symbol", "")),
            "num_kv_heads": scalars["num_kv_heads"]}
    meta["grid"] = [(capacity + 1) // 2 if meta["pair"] else capacity, scalars["num_kv_heads"], 1]
    meta["block"] = [int(kern.get("max_flat_workgroup_size", 512)), 1, 1]
    json.dump(meta, open(os.path.join(a.out, "meta.json"), "w"), indent=1)
    extra = {NAMES[i]: args[i].cpu() for i in (15, 16) if len(args) - 1 > i and torch.is_tensor(args[i])}
    torch.save({"work_info": args[12].cpu(), **extra}, os.path.join(a.out, "plan.pt"))
    torch.save({"pmax": args[0].cpu(), "psum": args[1].cpu(), "pout": args[2].cpu()}, os.path.join(a.out, "expect.pt"))
    print(json.dumps({k: meta[k] for k in ("launch", "grid", "block", "pair", "scalars")}), flush=True)
    print("kernel:", json.dumps(kern)[:1500], flush=True)


if __name__ == "__main__":
    main()
