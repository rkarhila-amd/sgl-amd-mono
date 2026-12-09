"""GPU idle time per decode step from profiler traces (best: GPU-only traces, /start_profile activities=["GPU"]).

All GPU activity of a rank (kernels, memcpy, memset on every stream) is merged into busy intervals; idle gaps are the
holes. Steps start at the DFLASH draft-block preparation kernel (--step-rx). Per rank: step period, GPU busy and idle
per step, and the gaps >= --min-gap us grouped by the kernel that ends them (where the GPU waits).

    python3 gpu_gaps.py <dir with the TP traces of one run> [--min-gap 20] [--top 6]
"""
import argparse
import collections
import gzip
import json
import re
import statistics
from pathlib import Path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir")
    ap.add_argument("--step-rx", default=r"_prepare_dflash_draft_block")
    ap.add_argument("--min-gap", type=float, default=20.0)
    ap.add_argument("--top", type=int, default=6)
    a = ap.parse_args()
    step_rx = re.compile(a.step_rx)
    files = sorted(Path(a.dir).glob("*TP-*trace.json*"), key=lambda p: int(re.search(r"TP-(\d+)", p.name).group(1)))
    allr = []
    for f in files:
        ev = json.load(gzip.open(f) if f.name.endswith(".gz") else open(f))["traceEvents"]
        g = sorted((e for e in ev if e.get("ph") == "X" and e.get("cat") in ("kernel", "gpu_memcpy", "gpu_memset")),
                   key=lambda e: e["ts"])
        starts = [e["ts"] for e in g if step_rx.search(e["name"])]
        steps = []
        for s0, s1 in zip(starts, starts[1:]):
            w = [e for e in g if s0 <= e["ts"] < s1]
            busy, gaps, end = 0.0, [], s0
            for e in w:
                if e["ts"] > end:
                    gaps.append((e["ts"] - end, e["name"]))
                busy += max(0.0, e["ts"] + e["dur"] - max(end, e["ts"]))
                end = max(end, e["ts"] + e["dur"])
            if s1 > end:
                gaps.append((s1 - end, "<next step start>"))
            steps.append({"period": s1 - s0, "busy": busy, "gaps": gaps})
        allr.append(steps)
        rank = re.search(r"TP-(\d+)", f.name).group(1)
        per = [s["period"] for s in steps]
        idle = [s["period"] - s["busy"] for s in steps]
        big = collections.defaultdict(list)
        for s in steps:
            for d, n in s["gaps"]:
                if d >= a.min_gap:
                    big[re.sub(r"<.*", "", n)[:60] or n].append(d)
        m = statistics.median
        print(f"rank {rank}: {len(steps)} steps, period med {m(per) / 1e3:.2f} ms, GPU idle med {m(idle) / 1e3:.3f} ms "
              f"({100 * m(idle) / m(per):.1f} %); gaps >= {a.min_gap:.0f} us a step: "
              f"{sum(len(v) for v in big.values()) / max(1, len(steps)):.1f}", flush=True)
        for n, v in sorted(big.items(), key=lambda kv: -sum(kv[1]))[:a.top]:
            print(f"     {sum(v) / len(steps):8.1f} us/step in {len(v) / len(steps):4.1f} gaps (med {m(v):6.1f}) before {n}")


if __name__ == "__main__":
    main()
