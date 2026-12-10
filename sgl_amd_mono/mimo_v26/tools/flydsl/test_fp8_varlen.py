"""Prefill (varlen route) test + benchmark for fp8 KV in AITER's FlyDSL MiMo attention (unified_attention_varlen.py):
one sequence, a chunk of Lq queries at the end of a context of ctx tokens (chunked prefill: queries are the last Lq
positions, causal bottom-right), MiMo's TP8 geometry (16 q heads on 1 kv head, Q/K 192, V 128, page 128).

  route      fp8 prefill chunks take a FlyDSL route (flydsl_decline_reason is None) with and without
             AITER_FLYDSL_FP8_VARLEN_MX=1.
  reference  FlyDSL fp8 (stage A; stage B with the MX knob) vs an fp32 reference, max abs err <= tol x max |ref|, and
             rel. L2; also FlyDSL bf16 on the dequantized values for comparison.
  bench      (--bench) ms per call for chunks of 32768 queries at ctx 256K / 512K / 1M: Triton fp8 (page 128), FlyDSL
             bf16 (dequantized values), FlyDSL fp8 stage A, stage B (MX); and TFLOP/s of the causal chunk.

    python3 test_fp8_varlen.py [--bench] [--out results.json]
"""
import argparse
import json
import os
import sys

import torch

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from test_fp8_pingpong import D, DV, FP8, PAGE, QH, decline, flydsl, inputs, time_ms  # noqa: E402


def prefill_inputs(ctx, lq, kv_dtype=FP8, seed=0, k_descale=1.0, v_descale=1.0):
    a = inputs(ctx, 1, kv_dtype=kv_dtype, qlen=lq, seed=seed, k_descale=k_descale, v_descale=v_descale)
    return a


def reference_prefill(a, ctx, lq, k_descale, v_descale):
    tok = torch.arange(ctx, device="cuda")
    pg = a["block_table"][0].long()[tok // PAGE]
    k = a["k"][pg, tok % PAGE, 0].float() * (k_descale if a["k"].dtype == FP8 else 1.0)
    v = a["v"][pg, tok % PAGE, 0].float() * (v_descale if a["v"].dtype == FP8 else 1.0)
    out = torch.empty(lq, QH, DV, device="cuda", dtype=torch.float32)
    for i0 in range(0, lq, 64):  # row blocks keep the score matrix small
        i1 = min(lq, i0 + 64)
        q = a["q"][i0:i1].float()
        sc = torch.einsum("qhd,kd->qhk", q, k) * a["softmax_scale"]
        pos = ctx - lq + torch.arange(i0, i1, device="cuda")
        sc = sc.masked_fill((tok[None, :] > pos[:, None])[:, None, :], float("-inf"))
        out[i0:i1] = torch.einsum("qhk,kd->qhd", torch.softmax(sc, -1), v)
    return out


def set_mx(on):
    os.environ["AITER_FLYDSL_FP8_VARLEN_MX"] = "1" if on else "0"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bench", action="store_true")
    ap.add_argument("--tol-a", type=float, default=2e-2)
    ap.add_argument("--tol-b", type=float, default=6e-2)
    ap.add_argument("--out", default="fp8_varlen.json")
    a_ = ap.parse_args()
    res, fails = {"checks": [], "bench": []}, 0

    def record(name, ok, **kw):
        nonlocal fails
        fails += not ok
        res["checks"].append({"name": name, "ok": bool(ok), **kw})
        print(f"{'PASS' if ok else 'FAIL'} {name} {kw}", flush=True)

    for mx in (False, True):
        set_mx(mx)
        r = decline(prefill_inputs(16384, 8192))
        record(f"route fp8 prefill mx={int(mx)}", r is None, reason=r)
    for ctx, lq in ((8192, 8192), (16384, 8192), (65536, 8192), (131072, 8192)):
        for kd, vd in ((1.0, 1.0), (0.5, 2.0)):
            tag = f"ctx {ctx} lq {lq} descale ({kd}, {vd})"
            try:
                a8 = prefill_inputs(ctx, lq, k_descale=kd, v_descale=vd)
                ref = reference_prefill(a8, ctx, lq, kd, vd)
                scale = ref.abs().max().item()
                ab = prefill_inputs(ctx, lq, kv_dtype=torch.bfloat16, k_descale=kd, v_descale=vd)
                set_mx(False)
                flydsl(ab)
                torch.cuda.synchronize()
                eb = (ab["out"].float() - ref).abs().max().item()
                for mx, tol in ((False, a_.tol_a), (True, a_.tol_b)):
                    set_mx(mx)
                    a8["out"].zero_()
                    flydsl(a8)
                    torch.cuda.synchronize()
                    o = a8["out"].float()
                    e = (o - ref).abs().max().item()
                    rel = ((o - ref).norm() / ref.norm()).item()
                    record(f"reference mx={int(mx)} {tag}", e <= tol * scale and torch.isfinite(o).all().item(),
                           max_abs_err=e, scale=scale, rel_l2=rel, bf16_err=eb)
            except Exception as ex:  # noqa: BLE001
                record(f"reference {tag}", False, error=f"{type(ex).__name__}: {str(ex)[:300]}")
            torch.cuda.empty_cache()
    set_mx(False)
    if a_.bench:
        from aiter.ops.triton.attention.unified_attention import unified_attention as triton_ua

        lq = 32768
        for ctx in (262144, 524288, 1048576):
            row = {"ctx": ctx, "lq": lq}
            flops = 2 * QH * lq * (ctx - lq / 2) * (D + DV)  # causal chunk at the end of ctx
            a8 = prefill_inputs(ctx, lq)

            def measure(key, fn):
                try:
                    row[key] = time_ms(fn, reps=5)
                    row[key + "_tflops"] = flops / row[key] / 1e9
                except Exception as ex:  # noqa: BLE001
                    row[key] = None
                    row[key + "_error"] = f"{type(ex).__name__}: {str(ex)[:200]}"

            measure("triton_fp8_ms", lambda: triton_ua(**{k: v for k, v in a8.items() if k != "sinks"}))
            set_mx(False)
            measure("flydsl_fp8_ms", lambda: flydsl(a8))
            set_mx(True)
            measure("flydsl_fp8_mx_ms", lambda: flydsl(a8))
            set_mx(False)
            del a8
            torch.cuda.empty_cache()
            ab = prefill_inputs(ctx, lq, kv_dtype=torch.bfloat16)
            measure("flydsl_bf16_ms", lambda: flydsl(ab))
            del ab
            torch.cuda.empty_cache()
            res["bench"].append(row)
            f = lambda k: (f"{row[k + '_ms']:.1f} ms ({row[k + '_ms_tflops']:.0f} TF/s)"  # noqa: E731
                           if row.get(k + "_ms") else "n/a")
            print(f"bench lq {lq} ctx {ctx:,}: triton fp8 {f('triton_fp8')}, flydsl bf16 {f('flydsl_bf16')}, "
                  f"flydsl fp8 {f('flydsl_fp8')}, flydsl fp8 mx {f('flydsl_fp8_mx')}", flush=True)
    json.dump(res, open(a_.out, "w"), indent=1)
    print(f"{fails} failed", flush=True)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
