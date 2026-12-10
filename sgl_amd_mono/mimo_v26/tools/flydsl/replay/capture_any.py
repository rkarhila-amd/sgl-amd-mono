"""Capture one launch of any FlyDSL (HIP module) kernel for a HIP-only replay (replay_any.py), in the image with AITER.

    python3 capture_any.py --out DIR --kernel SUBSTR --workload varlen --ctx 32768 --lq 16384 [--env K=V ...]

Pass 1 (subprocess, LD_PRELOAD=launch_shim.so, SHIM_DUMP_CO=1, SHIM_LOG_NAMES=1): runs the workload; the shim writes
every loaded code object and every launch's kernel name. The parent picks the one kernel name containing SUBSTR, the
code object that defines it, and its kernarg metadata (llvm-readelf --notes).
Pass 2 (subprocess, shim with SHIM_MATCH / SHIM_SIZES): runs the workload again; tensor_shim._run_compiled is wrapped
to snapshot every tensor argument of each launcher call before it; the call during which the shim dumped the matched
launch keeps its snapshot (before.pt) and the tensors it changed (after.pt). Every 8-byte word of the dumped
arguments that points into one of those tensors is recorded for relocation (meta.json "relocs").

Workloads (built in): varlen (test_fp8_varlen.prefill_inputs(ctx, lq) + FlyDSL route), decode
(test_fp8_pingpong.inputs(ctx, c)). The workload runs twice in each pass (warm-up + the captured call: --nth 1).
"""

import argparse
import gc
import glob
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))


def llvm_tool(name):
    for d in ["/opt/rocm/llvm/bin", *glob.glob("/opt/venv/lib/python3*/site-packages/_rocm_sdk_*/lib/llvm/bin"),
              *glob.glob("/opt/rocm*/llvm/bin")]:
        p = os.path.join(d, name)
        if os.path.exists(p):
            return p
    return name


def notes(path):
    import textwrap

    import yaml

    txt = subprocess.run([llvm_tool("llvm-readelf"), "--notes", path], capture_output=True, text=True).stdout
    lines = txt.splitlines()
    i = next(n for n, l in enumerate(lines) if l.strip() == "---")
    j = next(n for n in range(i + 1, len(lines)) if lines[n].strip() == "...")
    doc = yaml.safe_load(textwrap.dedent("\n".join(lines[i + 1:j])))
    out = {}
    for k in doc["amdhsa.kernels"]:
        kern = {key.lstrip("."): v for key, v in k.items() if key != ".args"}
        kern["args"] = [{key.lstrip("."): v for key, v in arg.items()} for arg in k.get(".args", [])]
        out[kern["name"]] = kern
    return out


def run_workload(a):
    import torch

    if a.workload == "varlen":
        from test_fp8_pingpong import flydsl
        from test_fp8_varlen import prefill_inputs

        x = prefill_inputs(a.ctx, a.lq)
    elif a.workload == "decode":
        from test_fp8_pingpong import flydsl, inputs

        x = inputs(a.ctx, a.c)
    else:
        raise SystemExit(f"unknown workload {a.workload}")
    for _ in range(a.nth + 1):
        flydsl(x)
        torch.cuda.synchronize()


def pass2(a):
    import torch

    import aiter.ops.flydsl.kernels.tensor_shim as ts

    ptrs = {}
    orig_ptr, orig_run = ts.ptr_arg, ts._run_compiled
    launch_txt = os.path.join(a.out, "launch.txt")
    kept = {}
    depth = [0]

    def raw(t):
        return t.detach().reshape(-1).contiguous().view(torch.uint8)

    def ptr_arg(t, dtype=None):
        r = orig_ptr(t, dtype)
        ptrs[id(r)] = t
        return r

    def run(exe, *args, **kw):
        if kept or depth[0]:
            return orig_run(exe, *args, **kw)
        tens = []
        live = None
        for x in args:
            t = ptrs.get(id(x), x)
            if isinstance(t, int) and not isinstance(t, bool) and t > (1 << 32):
                # a raw device address: the live CUDA tensor (storage) that contains it
                if live is None:
                    live = [o for o in gc.get_objects() if torch.is_tensor(o) and o.is_cuda]
                hits = [o for o in live if o.data_ptr() <= t < o.data_ptr() + max(o.numel() * o.element_size(), 1)]
                t = min(hits, key=lambda o: o.numel() * o.element_size()) if hits else None
            if torch.is_tensor(t) and t.is_cuda and all(t.data_ptr() != u.data_ptr() for u in tens):
                tens.append(t)
        before = [t.detach().clone() for t in tens]
        depth[0] += 1
        try:
            r = orig_run(exe, *args, **kw)
        finally:
            depth[0] -= 1
        torch.cuda.synchronize()
        if os.path.exists(launch_txt):
            kept["launcher"] = getattr(exe, "__name__", repr(exe))
            kept["after"] = {i: t.detach().clone() for i, t in enumerate(tens)
                             if not torch.equal(raw(t), raw(before[i]))}
            # pointers the launcher passed in some other form (e.g. flyc.from_c_void_p of a workspace address):
            # the live CUDA tensor holding them, assumed write-only for this kernel (before = its state after)
            kept["write_only"] = []
            lines = open(launch_txt).read().splitlines()
            words = []
            for l in lines[5:]:
                b = bytes.fromhex(l.split()[1])
                words += [int.from_bytes(b[w:w + 8], "little") for w in range(0, len(b) - 7, 8)]
            live = None
            for v in words:
                if v < (1 << 32) or any(t.data_ptr() <= v < t.data_ptr() + max(t.numel() * t.element_size(), 1)
                                        for t in tens):
                    continue
                if live is None:
                    live = [o for o in gc.get_objects() if torch.is_tensor(o) and o.is_cuda]
                hits = [o for o in live if o.data_ptr() <= v < o.data_ptr() + max(o.numel() * o.element_size(), 1)]
                if hits:
                    t = min(hits, key=lambda o: o.numel() * o.element_size())
                    kept["write_only"].append(len(tens))
                    tens.append(t)
                    before.append(t.detach().clone())
                    kept["after"][len(tens) - 1] = t.detach().clone()
            kept["tensors"] = tens
            kept["before"] = before
        return r

    ts.ptr_arg, ts._run_compiled = ptr_arg, run
    run_workload(a)
    assert kept, "the shim never dumped the launch inside a _run_compiled call"
    torch.save([t.cpu() for t in kept["before"]], os.path.join(a.out, "before.pt"))
    torch.save({i: t.cpu() for i, t in kept["after"].items()}, os.path.join(a.out, "after.pt"))
    info = {"launcher": kept["launcher"],
            "tensors": [{"ptr": t.data_ptr(), "nbytes": t.numel() * t.element_size(), "dtype": str(t.dtype),
                         "shape": list(t.shape), "stride": list(t.stride())} for t in kept["tensors"]],
            "changed": sorted(kept["after"]), "write_only": kept["write_only"]}
    json.dump(info, open(os.path.join(a.out, "pass2.json"), "w"), indent=1)


def sub(a, mode, env_extra):
    env = dict(os.environ)
    env.update(env_extra)
    env["LD_PRELOAD"] = a.shim
    env["SHIM_OUT"] = a.out
    cmd = [sys.executable, os.path.abspath(__file__), mode] + sys.argv[1:]
    r = subprocess.run(cmd, env=env, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"{mode} failed:\n{(r.stdout + r.stderr)[-3000:]}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--kernel", required=True, help="substring of the kernel name")
    ap.add_argument("--workload", default="varlen")
    ap.add_argument("--ctx", type=int, default=32768)
    ap.add_argument("--lq", type=int, default=16384)
    ap.add_argument("--c", type=int, default=16)
    ap.add_argument("--nth", type=int, default=0, help="capture the nth workload call's launch (0 = the first)")
    ap.add_argument("--shim", default="/tmp/launch_shim.so")
    ap.add_argument("--env", action="append", default=[], help="K=V for both passes (e.g. AITER_FLYDSL_FP8_VARLEN_MX=1)")
    mode = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] in ("--pass1", "--pass2") else None
    a = ap.parse_args([x for x in sys.argv[1:] if x not in ("--pass1", "--pass2")])
    for kv in a.env:
        k, _, v = kv.partition("=")
        os.environ[k] = v
    if mode == "--pass1":
        return run_workload(a)
    if mode == "--pass2":
        return pass2(a)
    os.makedirs(a.out, exist_ok=True)
    for f in glob.glob(os.path.join(a.out, "co-*.hsaco")) + glob.glob(os.path.join(a.out, "*.txt")):
        os.remove(f)
    sub(a, "--pass1", {"SHIM_DUMP_CO": "1", "SHIM_LOG_NAMES": "1"})
    names = sorted({l.split()[0] for l in open(os.path.join(a.out, "names.txt")) if a.kernel in l.split()[0]})
    assert len(names) == 1, f"kernel names matching {a.kernel!r}: {names}"
    name = names[0]
    co = None
    for p in sorted(glob.glob(os.path.join(a.out, "co-*.hsaco"))):
        try:
            kerns = notes(p)
        except Exception:  # noqa: BLE001
            continue
        if name in kerns:
            co, kern = p, kerns[name]
    assert co, f"no dumped code object defines {name}"
    os.replace(co, os.path.join(a.out, "kernel.hsaco"))
    for p in glob.glob(os.path.join(a.out, "co-*.hsaco")):
        os.remove(p)
    explicit = [x for x in kern["args"] if not x["value_kind"].startswith("hidden_")]
    sizes = ",".join(str(int(x["size"])) for x in explicit)
    sub(a, "--pass2", {"SHIM_MATCH": name, "SHIM_SIZES": sizes, "SHIM_NTH": str(a.nth)})
    lines = open(os.path.join(a.out, "launch.txt")).read().splitlines()
    hdr = {l.split()[0]: l.split()[1:] for l in lines[:4]}
    assert lines[4].startswith("params"), "packed-kernarg launches (extra) are not handled yet"
    params = [bytes.fromhex(l.split()[1]) for l in lines[5:5 + int(lines[4].split()[1])]]
    info = json.load(open(os.path.join(a.out, "pass2.json")))
    relocs = []
    for pi, b in enumerate(params):
        for w in range(0, len(b) - 7, 8):
            v = int.from_bytes(b[w:w + 8], "little")
            for ti, t in enumerate(info["tensors"]):
                if t["ptr"] <= v < t["ptr"] + max(t["nbytes"], 1):
                    relocs.append({"param": pi, "byte": w, "tensor": ti, "delta": v - t["ptr"]})
                    break
    for pi, x in enumerate(explicit):
        if x["value_kind"] == "global_buffer" and not any(r["param"] == pi for r in relocs):
            v = int.from_bytes(params[pi][:8], "little")
            assert v == 0, f"param {pi} ({x}) points at 0x{v:x}, outside every captured tensor"
    meta = {"kernel": kern, "name": name, "grid": [int(x) for x in hdr["grid"]],
            "block": [int(x) for x in hdr["block"]], "shmem": int(hdr["shmem"][0]),
            "params": [b.hex() for b in params], "relocs": relocs, "capture": vars(a), **info}
    json.dump(meta, open(os.path.join(a.out, "meta.json"), "w"), indent=1)
    print(f"captured {name}: grid {meta['grid']} block {meta['block']} shmem {meta['shmem']}, {len(params)} params, "
          f"{len(relocs)} pointers into {len(info['tensors'])} tensors, {len(info['changed'])} changed; "
          f"launcher {info['launcher']}; VGPRs {kern.get('vgpr_count')} SGPRs {kern.get('sgpr_count')}", flush=True)


if __name__ == "__main__":
    main()
