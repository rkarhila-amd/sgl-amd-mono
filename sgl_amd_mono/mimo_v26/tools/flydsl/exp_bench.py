"""Cost experiments for the fp8 FlyDSL kernel (TASK-fp8-exp.md): time one full-attention layer call at ctx 1M for
c in 1, 4, 16 with AITER_FLYDSL_FP8_EXPERIMENT set to each value (results are numerically wrong on purpose), plus
the unmodified fp8 kernel and bf16 for reference. One GPU.

    python3 exp_bench.py [--values skip_v_convert,skip_k_convert,skip_v_dma,skip_v_convert-skip_k_convert]
(a value with '-' sets several knobs: '-' -> ',')
"""

import argparse
import json
import os
import sys

import torch

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from test_fp8_pingpong import flydsl, inputs, time_ms  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--values", default="skip_v_convert,skip_k_convert,skip_v_dma,skip_v_convert-skip_k_convert")
    ap.add_argument("--ctx", type=int, default=1_000_000)
    ap.add_argument("--out", default="fp8_exp.json")
    a = ap.parse_args()
    rows = []
    for c in (1, 4, 16):
        x = inputs(a.ctx, c)
        row = {"c": c}
        os.environ["AITER_FLYDSL_FP8_EXPERIMENT"] = ""
        row["fp8"] = time_ms(lambda: flydsl(x))
        for v in a.values.split(","):
            os.environ["AITER_FLYDSL_FP8_EXPERIMENT"] = v.replace("-", ",")
            try:
                row[v] = time_ms(lambda: flydsl(x))
            except Exception as e:  # noqa: BLE001
                row[v] = None
                row[v + "_error"] = f"{type(e).__name__}: {str(e)[:200]}"
        os.environ["AITER_FLYDSL_FP8_EXPERIMENT"] = ""
        del x
        torch.cuda.empty_cache()
        xb = inputs(a.ctx, c, kv_dtype=torch.bfloat16)
        row["bf16"] = time_ms(lambda: flydsl(xb))
        del xb
        torch.cuda.empty_cache()
        rows.append(row)
        print(" ".join(f"{k}={v:.3f}" if isinstance(v, float) else f"{k}={v}" for k, v in row.items()
                       if not k.endswith("_error")), flush=True)
        for k, v in row.items():
            if k.endswith("_error"):
                print(f"  {k}: {v}", flush=True)
    with open(a.out, "w") as f:
        json.dump(rows, f, indent=1)


if __name__ == "__main__":
    main()
