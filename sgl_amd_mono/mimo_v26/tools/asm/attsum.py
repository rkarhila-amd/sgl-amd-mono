"""Summarize an ATT per-instruction stats CSV (rocprofv3 --att, stats_ui_output_*.csv): the hot loop (instructions hit
>= 50 % of the max) by category, and the top stalls.  python3 attsum.py <stats.csv> [<baseline stats.csv>]"""
import collections
import csv
import sys


def cat(x):
    op = x.split()[0]
    if "mfma" in op: return "mfma"
    if op.startswith("s_waitcnt"): return "waitcnt_lgkm" if "lgkm" in x else "waitcnt_vm"
    if op.startswith("s_barrier"): return "barrier"
    if op.startswith("ds_"): return "ds_read" if "read" in op else "ds_write"
    if op.startswith("buffer_"): return "buffer"
    if op.startswith("v_exp"): return "v_exp"
    if "cvt" in op: return "v_cvt"
    if op.startswith("s_nop"): return "s_nop"
    if op.startswith("s_"): return "salu"
    if op.startswith("v_"): return "valu"
    return op


def summary(path, top=12):
    rows = list(csv.DictReader(open(path)))
    mh = max(int(r["Hitcount"]) for r in rows)
    hot = [r for r in rows if int(r["Hitcount"]) >= mh * 0.5]
    c = collections.defaultdict(lambda: [0, 0, 0])
    for r in hot:
        k = cat(r["Instruction"]); c[k][0] += int(r["Hitcount"]); c[k][1] += int(r["Latency"]); c[k][2] += int(r["Stall"])
    T = sum(v[1] for v in c.values())
    print(f"== {path}: hot {len(hot)} instr, max hit {mh}, loop latency {T}")
    for k, v in sorted(c.items(), key=lambda kv: -kv[1][1]):
        print(f"  {k:13s} hits {v[0]:7d} lat {v[1]:9d} ({100 * v[1] / T:4.1f}%) stall {v[2]:9d}")
    print("  top stalls:")
    for r in sorted(rows, key=lambda r: -int(r["Stall"]))[:top]:
        print(f"   {int(r['Vaddr']):#x} hit {int(r['Hitcount']):5d} stall {int(r['Stall']):8d} {r['Instruction'][:90]}")
    return T


if __name__ == "__main__":
    for p in sys.argv[1:]:
        summary(p)
