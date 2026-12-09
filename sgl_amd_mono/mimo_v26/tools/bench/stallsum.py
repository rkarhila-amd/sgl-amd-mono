"""Summaries for the stallprobe step.

  steptime <dir>   per-rank CSVs of the sgl_mimo SGL_MIMO_STEPTIME feature: GPU idle at step boundaries (gpu_gap_ms)
                   and host timings per concurrency (bs), per rank and across ranks (the step pays the largest gap).
  pyspy <dir>      py-spy raw stacks (record --native --idle --threads): per rank, the main scheduler thread's samples
                   inside HIP calls with their leaf native frames, and the other threads that are inside HIP at all.
"""
import collections
import csv
import glob
import math
import re
import statistics
import sys


def q(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(p * len(v)))] if v else float("nan")


def steptime(d):
    ranks = {}
    for f in sorted(glob.glob(f"{d}/*.csv")):
        dev = re.search(r"dev(\d+)", f).group(1)
        rows = [r for r in csv.DictReader(open(f)) if r["step"] != "step"]
        ranks[int(dev)] = rows
    print(f"{len(ranks)} ranks, steps per rank {[len(v) for v in ranks.values()]}")
    modes = collections.Counter(r["mode"] for v in ranks.values() for r in v)
    print("modes:", dict(modes))
    for bs in sorted({int(r["bs"]) for v in ranks.values() for r in v}):
        print(f"== bs {bs}")
        per_step = collections.defaultdict(dict)
        for dev, rows in sorted(ranks.items()):
            sel = [r for r in rows if int(r["bs"]) == bs and not math.isnan(float(r["gpu_gap_ms"]))]
            if len(sel) < 5:
                continue
            g = [float(r["gpu_gap_ms"]) * 1e3 for r in sel]
            col = lambda k: [float(r[k]) for r in sel if r[k] not in ("nan", "")]  # noqa: E731
            print(f"  dev{dev}: n {len(sel):4d}  gap us med {q(g, .5):7.1f} p90 {q(g, .9):7.1f} max {max(g):7.1f} | "
                  f"gpu fwd ms med {q(col('gpu_fwd_ms'), .5):6.2f} | host us med/p90: prep {q(col('host_prep_us'), .5):6.0f}/"
                  f"{q(col('host_prep_us'), .9):6.0f} wait_stream {q(col('wait_stream_us'), .5):5.0f}/{q(col('wait_stream_us'), .9):5.0f}"
                  f" resolve_extras {q(col('resolve_extras_us'), .5):5.0f}/{q(col('resolve_extras_us'), .9):5.0f}"
                  f" resolve_seqlens {q(col('resolve_seqlens_us'), .5):5.0f}/{q(col('resolve_seqlens_us'), .9):5.0f}"
                  f" fwd {q(col('host_fwd_us'), .5):6.0f}")
            for r in sel:
                per_step[int(r["step"])][dev] = float(r["gpu_gap_ms"]) * 1e3
        full = [v for v in per_step.values() if len(v) == len(ranks)]
        if full:
            mx = [max(v.values()) for v in full]
            mn = [min(v.values()) for v in full]
            who = collections.Counter(max(v, key=v.get) for v in full)
            print(f"  across ranks ({len(full)} steps): max-gap med {q(mx, .5):.1f} us p90 {q(mx, .9):.1f}; "
                  f"min-gap med {q(mn, .5):.1f} us; rank with the largest gap: {dict(sorted(who.items()))}")


HIP = re.compile(r"\b(hip\w+|hsa\w+|amd::\w+|roc\w+)", re.I)


def pyspy(d):
    for f in sorted(glob.glob(f"{d}/pyspy-*.txt")):
        stacks = []
        for line in open(f):
            line = line.rstrip()
            if not line or " " not in line:
                continue
            st, n = line.rsplit(" ", 1)
            try:
                stacks.append((st.split(";"), int(n)))
            except ValueError:
                continue
        if not stacks:
            print(f"== {f}: no samples")
            continue
        threads = collections.Counter()
        for fr, n in stacks:
            threads[fr[0]] += n
        main = max(threads, key=threads.get) if threads else None
        # the main scheduler thread: the one whose stacks contain event_loop
        for t in threads:
            if any("event_loop" in x for fr, _ in stacks if fr[0] == t for x in fr):
                main = t
                break
        tot = threads[main]
        inhip = collections.Counter()
        hip_calls = collections.Counter()
        for fr, n in stacks:
            if fr[0] != main:
                continue
            hips = [x for x in fr if HIP.search(x)]
            if hips:
                hip_calls[HIP.search(hips[0]).group(1)] += n
                inhip[" < ".join(x.split(" (")[0][:45] for x in reversed(fr[-6:]))] += n
        print(f"== {f.split('/')[-1]}: {sum(threads.values())} samples, {len(threads)} threads; main {main[:40]} "
              f"{tot} samples, in HIP {sum(hip_calls.values())} ({100 * sum(hip_calls.values()) / max(1, tot):.1f} %)")
        for c, n in hip_calls.most_common(6):
            print(f"     {n:5d} {c}")
        print("   main-thread leaf frames inside HIP (leaf < ... < caller):")
        for s, n in inhip.most_common(6):
            print(f"     {n:5d} {s[:230]}")
        others = collections.Counter()
        for fr, n in stacks:
            if fr[0] != main and any(HIP.search(x) for x in fr):
                others[fr[0][:40] + " :: " + " < ".join(x.split(" (")[0][:40] for x in reversed(fr[-4:]))] += n
        if others:
            print("   other threads inside HIP:")
            for s, n in others.most_common(6):
                print(f"     {n:5d} {s[:230]}")


if __name__ == "__main__":
    {"steptime": steptime, "pyspy": pyspy}[sys.argv[1]](sys.argv[2])
