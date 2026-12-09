"""Cross-rank skew in a profiled MiMo decode window (decode_bench.py --profile-steps, all TP ranks' traces).

Each rank's GPU kernels are split at its all-reduce kernels (the same sequence on every rank: TP all-reduce after
o_proj and after the MoE in every layer). For all-reduce i: the compute before it on each rank (segment), and the
all-reduce's duration. An all-reduce on a rank lasts until the slowest rank arrives, so its duration minus the
fastest rank's duration for the same call is (mostly) waiting for the other ranks. Reports, per segment type (MoE /
other): waiting per step, the spread of the segment compute across ranks, whether the slowest rank is always the same
one, and the correlation between a rank's segment compute and its all-reduce duration.

    python3 rank_skew.py <dir with the 8 TP traces of one run> [--steps 20] [--json out.json]
"""
import argparse
import collections
import gzip
import json
import re
import statistics
from pathlib import Path

AR = re.compile(r"allreduce|all_reduce|quick_?reduce|cross_device_reduce|lamport|custom_ar|reduce_scatter|allgather_vec|"
                r"all_gather|nccl|rccl", re.I)
ATTN = re.compile(r"pa_decode|unified_attention|_kernel_unified|reduce_segments|paged_attention|attn", re.I)
MOE = re.compile(r"moe|fused_experts|topk|grouped|expert|sort|mxfp4|ck_moe|fmoe", re.I)


def kernels(path):
    ev = json.load(gzip.open(path) if str(path).endswith(".gz") else open(path))["traceEvents"]
    k = [e for e in ev if e.get("ph") == "X" and e.get("cat") in ("kernel", "gpu_kernel", "Kernel")]
    # the main compute stream = the one with the all-reduces
    st = collections.Counter((e.get("pid"), e.get("tid")) for e in k if AR.search(e["name"])).most_common(1)[0][0]
    return sorted((e for e in k if (e.get("pid"), e.get("tid")) == st), key=lambda e: e["ts"])


def segments(ks):
    """[(segment kernels, all-reduce kernel)] in order."""
    out, cur = [], []
    for e in ks:
        if AR.search(e["name"]):
            out.append((cur, e))
            cur = []
        else:
            cur.append(e)
    return out


def corr(xs, ys):
    mx, my = statistics.mean(xs), statistics.mean(ys)
    sx = sum((x - mx) ** 2 for x in xs) ** .5
    sy = sum((y - my) ** 2 for y in ys) ** .5
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / (sx * sy) if sx and sy else 0.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir")
    ap.add_argument("--steps", type=int, default=20)
    ap.add_argument("--json", default=None)
    a = ap.parse_args()
    files = sorted(Path(a.dir).glob("*TP-*trace.json*"), key=lambda p: int(re.search(r"TP-(\d+)", p.name).group(1)))
    ranks = [segments(kernels(f)) for f in files]
    n = min(len(r) for r in ranks)
    if len({len(r) for r in ranks}) > 1:
        print(f"note: all-reduce counts differ across ranks {[len(r) for r in ranks]}; using the first {n}")
    stats = collections.defaultdict(lambda: {"n": 0, "wait": 0.0, "ar_min": 0.0, "comp_spread": [], "comp_mean": [],
                                             "slowest": collections.Counter(), "corr": []})
    for i in range(n):
        segs = [r[i][0] for r in ranks]
        ar = [r[i][1]["dur"] for r in ranks]
        kind = "moe" if any(MOE.search(e["name"]) and not ATTN.search(e["name"]) for e in segs[0]) else (
            "attn" if any(ATTN.search(e["name"]) for e in segs[0]) else "other")
        comp = [sum(e["dur"] for e in s) for s in segs]
        s = stats[kind]
        s["n"] += 1
        s["wait"] += sum(x - min(ar) for x in ar) / len(ar)
        s["ar_min"] += min(ar)
        s["comp_spread"].append(max(comp) - min(comp))
        s["comp_mean"].append(statistics.mean(comp))
        s["slowest"][max(range(len(comp)), key=comp.__getitem__)] += 1
        s["corr"].append(corr(comp, ar))
    res = {"ranks": len(files), "allreduces": n, "per_kind": {}}
    print(f"{a.dir}: {len(files)} ranks, {n} all-reduces ({n / a.steps:.0f} a step)")
    for kind, s in sorted(stats.items(), key=lambda kv: -kv[1]["wait"]):
        k = {"per_step": s["n"] / a.steps, "wait_ms_per_step": s["wait"] / a.steps / 1e3,
             "ar_floor_ms_per_step": s["ar_min"] / a.steps / 1e3,
             "segment_compute_us_mean": statistics.mean(s["comp_mean"]),
             "segment_spread_us_median": statistics.median(s["comp_spread"]),
             "segment_spread_us_p90": sorted(s["comp_spread"])[int(.9 * len(s["comp_spread"]))],
             "slowest_rank_counts": dict(sorted(s["slowest"].items())),
             "corr_compute_vs_ar_median": statistics.median(s["corr"])}
        res["per_kind"][kind] = k
        print(f"  {kind:5s} {k['per_step']:5.0f}/step: waiting {k['wait_ms_per_step']:.2f} ms/step (rank mean), "
              f"AR floor {k['ar_floor_ms_per_step']:.2f} ms/step; segment compute mean {k['segment_compute_us_mean']:.0f} us, "
              f"spread across ranks median {k['segment_spread_us_median']:.1f} / p90 {k['segment_spread_us_p90']:.1f} us; "
              f"corr(compute, AR) median {k['corr_compute_vs_ar_median']:+.2f}; slowest rank {k['slowest_rank_counts']}")
    if a.json:
        Path(a.json).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()


def decompose(ranks, n, steps):
    """Static vs dynamic skew: per-rank mean offset per segment slot (segment index within a step), and the waiting
    (max - mean of segment compute over ranks) as measured, with static offsets removed, and with MoE segments
    perfectly balanced (all ranks at the mean)."""
    per_step = n // steps
    kinds = []
    comp = []
    for i in range(n):
        segs = [r[i][0] for r in ranks]
        kinds.append("moe" if any(MOE.search(e["name"]) and not ATTN.search(e["name"]) for e in segs[0]) else
                     ("attn" if any(ATTN.search(e["name"]) for e in segs[0]) else "other"))
        comp.append([sum(e["dur"] for e in s) for s in segs])
    R = len(ranks)
    # static offset of rank r at slot j: mean over steps of (comp - mean over ranks)
    off = [[statistics.mean(comp[s * per_step + j][r] - statistics.mean(comp[s * per_step + j])
                            for s in range(steps)) for r in range(R)] for j in range(per_step)]
    out = collections.defaultdict(lambda: [0.0, 0.0, 0.0])
    for i in range(steps * per_step):
        c, j = comp[i], i % per_step
        m = statistics.mean(c)
        w = max(c) - m
        cs = [c[r] - off[j][r] for r in range(R)]
        ws = max(cs) - statistics.mean(cs)
        out[kinds[i]][0] += w
        out[kinds[i]][1] += ws
        out[kinds[i]][2] += 0.0 if kinds[i] == "moe" else ws
    rank_static = [statistics.mean(off[j][r] for j in range(per_step)) for r in range(R)]
    return {k: [v / steps / 1e3 for v in vals] for k, vals in out.items()}, rank_static


if __name__ == "__main__" and "--decompose" in sys.argv:
    pass
