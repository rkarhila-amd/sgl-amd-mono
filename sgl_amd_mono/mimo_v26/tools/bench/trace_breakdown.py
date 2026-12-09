"""Per-step GPU time breakdown of a profiled MiMo decode window (decode_bench.py --profile-steps), one rank.

Reads a torch-profiler Chrome trace (.json or .json.gz) as SGLang writes it per TP rank, takes the GPU kernel events,
and reports per decode step: total kernel time, time per group (verify attention, MoE, GEMM, all-reduce, norm / rope /
KV write, sampling / draft, other), and the top kernels. The step count is the number of target-verify attention
launches / 10 (MiMo-V2.6-Pro's full-attention layers per verify step; --full-layers, --full-rx).

    python3 trace_breakdown.py <trace.json.gz> [--full-layers 10] [--top 25] [--json out.json]
    python3 trace_breakdown.py <dir with the TP-0 trace>     (picks the TP-0 file)
Kernel time on one stream is not wall time: overlap and gaps are not shown. Compare groups and ratios, and the total
to the decode_bench step time (the gap is launch / host overhead and idle).
"""

import argparse
import collections
import gzip
import json
import re
import sys
from pathlib import Path

GROUPS = [  # first match wins; refine against the real kernel names once a trace is in
    ("draft", r"dflash|draft"),
    ("verify_attn", r"unified_attention|_kernel_unified|attn_fwd|reduce_segments|paged_attention|pa_decode|(?<!d)flash"),
    ("allreduce", r"allreduce|all_reduce|quick_?reduce|qr_|cross_device|rccl|nccl|custom_ar|reduce_scatter|allgather|all_gather"),
    ("moe", r"moe|fused_experts|topk|grouped|expert|sort|mxfp4|flydsl"),
    ("gemm", r"gemm|matmul|_mm_|Cijk|hipblaslt|wvSplitK|skinny|tgemm|bpreshuffle|a8w8|blockscale"),
    ("norm_rope_kv", r"norm|rope|rotary|reshape_and_cache|cache|kv_|fused_qk"),
    ("sample", r"sampl|argmax|softmax|verify|accept|embedding|logit"),
]


def load(path):
    p = Path(path)
    if p.is_dir():
        cands = sorted(x for x in p.rglob("*.json*") if re.search(r"TP-?0[^0-9]|rank-?0[^0-9]|-0\.", x.name))
        if not cands:
            cands = sorted(p.rglob("*.json*"))
        if not cands:
            sys.exit(f"no trace under {p}")
        p = cands[0]
        print(f"trace: {p}")
    op = gzip.open if p.suffix == ".gz" else open
    with op(p, "rt") as f:
        return json.load(f)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("trace")
    ap.add_argument("--full-layers", type=int, default=10,
                    help="full-attention layers per verify step (MiMo-V2.6-Pro: 10); steps = their kernel calls / this")
    ap.add_argument("--full-rx", default=r"unified_attention_3d|pa_decode_pingpong(?!.*_sw)",
                    help="regex of the full-attention kernel (one call per full layer per step)")
    ap.add_argument("--top", type=int, default=25)
    ap.add_argument("--json")
    a = ap.parse_args()
    d = load(a.trace)
    ev = d["traceEvents"] if isinstance(d, dict) else d
    kern = [e for e in ev if e.get("ph") == "X" and e.get("cat") in ("kernel", "gpu_memcpy", "gpu_memset")]
    if not kern:
        sys.exit("no GPU kernel events (cat kernel) in the trace")
    full = [e for e in kern if re.search(a.full_rx, e["name"], re.I)]
    steps = max(1, round(len(full) / a.full_layers))
    t0, t1 = min(e["ts"] for e in kern), max(e["ts"] + e["dur"] for e in kern)
    by_name = collections.Counter()
    calls = collections.Counter()
    for e in kern:
        by_name[e["name"]] += e["dur"]
        calls[e["name"]] += 1
    groups = collections.Counter()
    for n, t in by_name.items():
        g = next((g for g, rx in GROUPS if re.search(rx, n, re.I)), "other")
        groups[g] += t
    total = sum(by_name.values())
    print(f"{len(kern)} kernel events, window {(t1 - t0) / 1e3:.1f} ms, {len(full)} full-attention launches -> "
          f"{steps} verify steps ({a.full_layers} full layers each)")
    print(f"kernel time per step: {total / steps / 1e3:.3f} ms (window per step {(t1 - t0) / steps / 1e3:.3f} ms)")
    for g, t in groups.most_common():
        print(f"  {g:13s} {t / steps / 1e3:8.3f} ms/step  {100 * t / total:5.1f} %")
    print(f"top {a.top} kernels (ms/step, calls/step):")
    for n, t in by_name.most_common(a.top):
        print(f"  {t / steps / 1e3:8.3f}  {calls[n] / steps:6.1f}  {n[:140]}")
    if a.json:
        Path(a.json).write_text(json.dumps({
            "steps": steps, "kernel_ms_per_step": total / steps / 1e3, "window_ms_per_step": (t1 - t0) / steps / 1e3,
            "groups_ms_per_step": {g: t / steps / 1e3 for g, t in groups.items()},
            "top": [(n, t / steps / 1e3, calls[n] / steps) for n, t in by_name.most_common(a.top)]}, indent=1))


if __name__ == "__main__":
    main()
