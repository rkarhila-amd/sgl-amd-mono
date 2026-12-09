"""Acceptance test + benchmark for fp8 KV in AITER's FlyDSL MiMo attention (aiter.ops.flydsl.unified_attention_bf16,
kernels/pa_decode_pingpong.py), the first kernel task of mimo/STATUS.md §2d. One GPU, no server.

The geometry is MiMo-V2.6-Pro's per TP8 rank: 16 q heads on 1 kv head, Q/K 192, V 128, page 128, DFLASH verify
(8 query rows per sequence, the uniform route) and the sliding-window layers (window 128, f32 sinks, the window
route). Q and out stay bf16; K/V are float8_e4m3fn with scalar k_descale / v_descale tensors, as SGLang passes them.

Checks (exit 1 on any failure):
  route     fp8 K/V take the uniform and window routes (flydsl_decline_reason is None); the varlen route (prefill,
            > 8 query rows) declines fp8 with a reason that names the KV dtype.
  match     FlyDSL fp8 == FlyDSL bf16 on the dequantized values (fp8 * descale, exact in bf16 for power-of-two
            descales), max abs diff <= --match-tol x max |out|; descales (1, 1) and (0.5, 2).
  reference FlyDSL fp8 vs an fp32 reference of the same attention, max abs diff <= --ref-tol x max |ref|.
Benchmark (--bench): ms per call at ctx 1,000,000 for c in 1, 4, 16: FlyDSL fp8, FlyDSL bf16, Triton fp8 (page 128).

    python3 test_fp8_pingpong.py [--bench] [--out results.json]
"""

import argparse
import json
import statistics
import sys

import torch

QH, KVH, D, DV, QLEN, PAGE, WINDOW = 16, 1, 192, 128, 8, 128, 128
FP8 = torch.float8_e4m3fn


def inputs(ctx, c, *, kv_dtype=FP8, qlen=QLEN, window=0, seed=0, k_descale=1.0, v_descale=1.0):
    g = torch.Generator(device="cuda").manual_seed(seed)
    pages_per_seq = -(-ctx // PAGE)
    n_pages = pages_per_seq * c + 3
    k8 = (torch.randn(n_pages, PAGE, KVH, D, device="cuda", generator=g) * 0.5).to(FP8)
    v8 = (torch.randn(n_pages, PAGE, KVH, DV, device="cuda", generator=g) * 0.5).to(FP8)
    perm = torch.randperm(n_pages, device="cuda", generator=g).to(torch.int32)
    a = dict(
        q=torch.randn(c * qlen, QH, D, device="cuda", generator=g, dtype=torch.bfloat16),
        out=torch.empty(c * qlen, QH, DV, device="cuda", dtype=torch.bfloat16),
        cu_seqlens_q=torch.arange(0, (c + 1) * qlen, qlen, device="cuda", dtype=torch.int32),
        max_seqlen_q=qlen,
        seqused_k=torch.full((c,), ctx, device="cuda", dtype=torch.int32),
        max_seqlen_k=ctx,
        softmax_scale=D ** -0.5,
        causal=True,
        window_size=(window - 1, 0) if window else (-1, -1),
        block_table=perm[: c * pages_per_seq].view(c, pages_per_seq).contiguous(),
        softcap=0,
        q_descale=None,
        sinks=(torch.randn(QH, device="cuda", generator=g) if window else None),
    )
    if kv_dtype == FP8:
        a.update(k=k8, v=v8,
                 k_descale=torch.full((), k_descale, device="cuda", dtype=torch.float32),
                 v_descale=torch.full((), v_descale, device="cuda", dtype=torch.float32))
    else:  # the same values, dequantized: exact in bf16 for power-of-two descales
        a.update(k=(k8.float() * k_descale).to(torch.bfloat16), v=(v8.float() * v_descale).to(torch.bfloat16),
                 k_descale=None, v_descale=None)
    return a


def reference(a, ctx, c, k_descale, v_descale, window=0):
    out = torch.empty(c * QLEN, QH, DV, device="cuda", dtype=torch.float32)
    tok = torch.arange(ctx, device="cuda")
    for s in range(c):
        pg = a["block_table"][s].long()[tok // PAGE]
        k = a["k"][pg, tok % PAGE, 0].float() * (k_descale if a["k"].dtype == FP8 else 1.0)
        v = a["v"][pg, tok % PAGE, 0].float() * (v_descale if a["v"].dtype == FP8 else 1.0)
        q = a["q"][s * QLEN:(s + 1) * QLEN].float()
        sc = torch.einsum("qhd,kd->qhk", q, k) * a["softmax_scale"]
        lim = ctx - QLEN + torch.arange(QLEN, device="cuda")
        mask = tok[None, :] > lim[:, None]
        if window:
            mask |= tok[None, :] <= lim[:, None] - window
        sc = sc.masked_fill(mask[:, None, :], float("-inf"))
        if a["sinks"] is not None:  # one more zero-value logit per head
            sink = a["sinks"].float()[None, :, None].expand(QLEN, QH, 1)
            p = torch.softmax(torch.cat([sc, sink], -1), -1)[..., :-1]
        else:
            p = torch.softmax(sc, -1)
        out[s * QLEN:(s + 1) * QLEN] = torch.einsum("qhk,kd->qhd", p, v)
    return out


def flydsl(a, explicit=True):
    from aiter.ops.flydsl.unified_attention_bf16 import unified_attention_flydsl

    return unified_attention_flydsl(**a, explicit=explicit)


def decline(a):
    from aiter.ops.flydsl.unified_attention_bf16 import flydsl_decline_reason

    keys = ("q", "k", "v", "out", "cu_seqlens_q", "max_seqlen_q", "seqused_k", "max_seqlen_k", "softmax_scale",
            "causal", "window_size", "block_table", "softcap", "q_descale", "k_descale", "v_descale")
    return flydsl_decline_reason(**{k: a[k] for k in keys}, sinks=a["sinks"])


def time_ms(fn, reps=20):
    for _ in range(3):
        fn()
    torch.cuda.synchronize()
    ts = []
    for _ in range(reps):
        e0, e1 = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
        e0.record()
        fn()
        e1.record()
        e1.synchronize()
        ts.append(e0.elapsed_time(e1))
    return statistics.median(ts)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bench", action="store_true")
    ap.add_argument("--match-tol", type=float, default=2e-3)
    ap.add_argument("--ref-tol", type=float, default=2e-2)
    ap.add_argument("--out", default="fp8_pingpong.json")
    ap.add_argument("--qk-fp8", action="store_true",
                    help="v2a: AITER_FLYDSL_FP8_QK=1 (fp8 Q, fp8 QK MFMAs): match vs fp8 v1 within --qk-match-tol, "
                         "reference within --qk-ref-tol, bench v1 vs v2a")
    ap.add_argument("--pv-mx", action="store_true",
                    help="v2b: AITER_FLYDSL_FP8_PV=1 (MXFP8 P x V): with and without fp8 QK, match vs the same kernel "
                         "with bf16 PV within --qk-match-tol, reference within --qk-ref-tol (incl. 1M c1), bench")
    ap.add_argument("--qk-match-tol", type=float, default=2e-2)
    ap.add_argument("--qk-ref-tol", type=float, default=5e-2)
    a_ = ap.parse_args()
    res = {"checks": [], "bench": []}
    fails = 0

    def record(name, ok, **kw):
        nonlocal fails
        fails += not ok
        res["checks"].append({"name": name, "ok": bool(ok), **kw})
        print(f"{'PASS' if ok else 'FAIL'} {name} {kw}", flush=True)

    # route
    for window in (0, WINDOW):
        r = decline(inputs(4096, 2, window=window))
        record(f"route fp8 {'window' if window else 'uniform'}", r is None, reason=r)
    r = decline(inputs(4096, 2, qlen=32))
    record("route fp8 varlen declines naming the dtype", r is not None and ("fp8" in r.lower() or "float8" in r.lower()
                                                                             or "dtype" in r.lower()), reason=r)
    import os

    def qk_mode(on):
        os.environ["AITER_FLYDSL_FP8_QK"] = "1" if on else "0"

    def pv_mode(on):
        os.environ["AITER_FLYDSL_FP8_PV"] = os.environ.get("PV_MX_LEVEL", "1") if on else "0"

    if a_.pv_mx:
        # v2b: P x V in MXFP8; base = the same kernel with bf16 PV (v2a with fp8 QK, v1 without)
        for qk in (True, False):
            name = "pvmx+qk8" if qk else "pvmx"
            qk_mode(qk)
            cases = [(w, ctx, c) for w in (0, WINDOW) for ctx, c in ((300, 1), (4096, 4), (65536, 2), (65536, 16))]
            if qk:
                cases.append((0, 1_000_000, 1))
            for window, ctx, c in cases:
                tag = f"ctx {ctx} c{c} {'window' if window else 'full'}"
                try:
                    a8 = inputs(ctx, c, window=window, k_descale=0.5, v_descale=2.0)
                    pv_mode(False)
                    flydsl(a8)
                    torch.cuda.synchronize()
                    base = a8["out"].float().clone()
                    pv_mode(True)
                    flydsl(a8)
                    torch.cuda.synchronize()
                    new = a8["out"].float()
                    d = (new - base).abs().max().item()
                    record(f"{name} vs bf16 PV {tag}", d <= a_.qk_match_tol * base.abs().max().item()
                           and torch.isfinite(new).all().item(), max_abs_diff=d, scale=base.abs().max().item())
                    if (ctx <= 65536 and c <= 4) or ctx == 1_000_000:
                        ref = reference(a8, ctx, c, 0.5, 2.0, window)
                        e = (new - ref).abs().max().item()
                        rel = ((new - ref).norm() / ref.norm()).item()
                        record(f"{name} reference {tag}", e <= a_.qk_ref_tol * ref.abs().max().item(), max_abs_err=e,
                               base_err=(base - ref).abs().max().item(), rel_l2=rel,
                               base_rel_l2=((base - ref).norm() / ref.norm()).item())
                        del ref
                except Exception as ex:  # noqa: BLE001
                    record(f"{name} {tag}", False, error=f"{type(ex).__name__}: {str(ex)[:300]}")
                torch.cuda.empty_cache()
        pv_mode(False)
        qk_mode(False)
    if a_.qk_fp8:
        # v2a: approximate (fp8 Q); compare with v1 on the same inputs and with the fp32 reference
        for window in (0, WINDOW):
            for ctx, c in ((300, 1), (4096, 4), (65536, 2), (65536, 16)):
                tag = f"ctx {ctx} c{c} {'window' if window else 'full'}"
                try:
                    a8 = inputs(ctx, c, window=window, k_descale=0.5, v_descale=2.0)
                    qk_mode(False)
                    flydsl(a8)
                    torch.cuda.synchronize()
                    v1 = a8["out"].float().clone()
                    qk_mode(True)
                    flydsl(a8)
                    torch.cuda.synchronize()
                    v2 = a8["out"].float()
                    d = (v2 - v1).abs().max().item()
                    record(f"qk8 vs v1 {tag}", d <= a_.qk_match_tol * v1.abs().max().item()
                           and torch.isfinite(v2).all().item(), max_abs_diff=d, scale=v1.abs().max().item())
                    if ctx <= 65536 and c <= 4:
                        ref = reference(a8, ctx, c, 0.5, 2.0, window)
                        e = (v2 - ref).abs().max().item()
                        record(f"qk8 reference {tag}", e <= a_.qk_ref_tol * ref.abs().max().item(), max_abs_err=e,
                               v1_err=(v1 - ref).abs().max().item())
                except Exception as ex:  # noqa: BLE001
                    record(f"qk8 {tag}", False, error=f"{type(ex).__name__}: {str(ex)[:300]}")
                torch.cuda.empty_cache()
        qk_mode(False)
    # match + reference
    for window in (0, WINDOW) if not (a_.qk_fp8 or a_.pv_mx) else ():
        for ctx, c in ((300, 1), (4096, 4), (65536, 2), (65536, 16)):
            for kd, vd in ((1.0, 1.0), (0.5, 2.0)):
                tag = f"ctx {ctx} c{c} {'window' if window else 'full'} descale ({kd}, {vd})"
                try:
                    a8 = inputs(ctx, c, window=window, k_descale=kd, v_descale=vd)
                    ab = inputs(ctx, c, kv_dtype=torch.bfloat16, window=window, k_descale=kd, v_descale=vd)
                    flydsl(a8)
                    flydsl(ab)
                    torch.cuda.synchronize()
                    o8, ob = a8["out"].float(), ab["out"].float()
                    scale = ob.abs().max().item()
                    d = (o8 - ob).abs().max().item()
                    record(f"match {tag}", d <= a_.match_tol * scale and torch.isfinite(o8).all().item(),
                           max_abs_diff=d, scale=scale)
                    if ctx <= 65536 and c <= 4:
                        ref = reference(a8, ctx, c, kd, vd, window)
                        e = (o8 - ref).abs().max().item()
                        record(f"reference {tag}", e <= a_.ref_tol * ref.abs().max().item(), max_abs_err=e)
                except Exception as ex:  # noqa: BLE001
                    record(f"match {tag}", False, error=f"{type(ex).__name__}: {str(ex)[:300]}")
                torch.cuda.empty_cache()
    # benchmark
    if a_.bench:
        from aiter.ops.triton.attention.unified_attention import unified_attention as triton_ua

        ctx = 1_000_000
        for c in (1, 4, 16):
            row = {"ctx": ctx, "c": c}

            def measure(key, fn):
                try:
                    row[key] = time_ms(fn)
                except Exception as ex:  # noqa: BLE001 (before the fp8 kernel exists, fp8 FlyDSL raises)
                    row[key] = None
                    row[key + "_error"] = f"{type(ex).__name__}: {str(ex)[:200]}"

            a8 = inputs(ctx, c)
            measure("flydsl_fp8_ms", lambda: flydsl(a8))
            if a_.qk_fp8 or a_.pv_mx:
                qk_mode(True)
                measure("flydsl_fp8_qk8_ms", lambda: flydsl(a8))
                if a_.pv_mx:
                    pv_mode(True)
                    measure("flydsl_fp8_mx_ms", lambda: flydsl(a8))
                    pv_mode(False)
                qk_mode(False)
            measure("triton_fp8_ms", lambda: triton_ua(**{k: v for k, v in a8.items() if k != "sinks"}))
            del a8
            torch.cuda.empty_cache()
            ab = inputs(ctx, c, kv_dtype=torch.bfloat16)
            measure("flydsl_bf16_ms", lambda: flydsl(ab))
            del ab
            torch.cuda.empty_cache()
            gb8 = c * ctx * (D + DV) / 1e9
            for k in ("flydsl_fp8", "flydsl_fp8_qk8", "flydsl_fp8_mx", "triton_fp8"):
                if row.get(k + "_ms"):
                    row[k + "_GBps"] = gb8 / row[k + "_ms"] * 1e3
            if row.get("flydsl_bf16_ms"):
                row["flydsl_bf16_GBps"] = 2 * gb8 / row["flydsl_bf16_ms"] * 1e3
            res["bench"].append(row)
            f = lambda k: f"{row[k + '_ms']:.3f} ms ({row[k + '_GBps']:.0f} GB/s)" if row.get(k + "_ms") else "n/a"  # noqa: E731
            print(f"bench ctx {ctx:,} c{c}: flydsl fp8 {f('flydsl_fp8')}, "
                  + (f"fp8 qk8 {f('flydsl_fp8_qk8')}, " if (a_.qk_fp8 or a_.pv_mx) else "")
                  + (f"fp8 mx {f('flydsl_fp8_mx')}, " if a_.pv_mx else "")
                  + f"flydsl bf16 {f('flydsl_bf16')}, triton fp8 {f('triton_fp8')}", flush=True)
    with open(a_.out, "w") as f:
        json.dump(res, f, indent=1)
    print(f"{fails} failed", flush=True)
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
