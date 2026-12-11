# MiMo-V2.6-Pro decode and prefill on MI355X (work in progress)

Long-context decode and prefill for MiMo-V2.6-Pro-RL on 8 x MI355X (TP8 EP8, fp8 KV cache, DFLASH 8 draft tokens, ISL up to 1M):
SGLang general-plugin features, the AITER kernel work they rely on, and the tools used to measure them. Not yet
integrated with the monokernel spec registry of this package; the features here are standalone hooks.

## Pieces and where they live

| Piece | Where |
| --- | --- |
| SGLang stack (#41573 + #50327 + #46850 + #51019 + a rebase of #44272) | `rkarhila-amd/sglang` branch `akd/mimo-v26-stack` |
| + fused RoPE / V scale / KV insert for an fp8 KV cache (upstreamable form of `SGL_MIMO_FUSED_FRONT_FP8`) | `rkarhila-amd/sglang` branch `akd/mimo-v26-decode` |
| AITER stack (5353593cd + #8114 + #8104 + #8115 merged) | `rkarhila-amd/aiter` branch `akd/mimo-v26-stack` |
| FlyDSL MiMo attention with an fp8 KV cache (v1 .. v2f) | `rkarhila-amd/aiter` branch `akd/mimo-v26-fp8-attention`; the same as patches in `aiter/` |
| Tuned fp8 blockscale GEMMs for MiMo decode shapes (qkv N3392 K6144: 28.3 -> ~15 us cold) | `rkarhila-amd/aiter` `akd/mimo-v26-fp8-attention`, `aiter/configs/model_configs/a8w8_blockscale_bpreshuffle_tuned_gemm_mimo_v26.csv` (also in the patch here) |
| FlyDSL fp8 varlen (prefill) attention, tuned prefill GEMM rows | `rkarhila-amd/aiter` branch `akd/mimo-v26-fp8-prefill`; the same in `aiter/20-*.patch` here |
| One `seq_lens + max_q_len` a verify forward (SGLang) | `rkarhila-amd/sglang` branch `akd/mimo-v26-verify`; `sglang/51-verify-seqused-once.patch` here |
| Plugin features (below) | `hooks.py` here |
| Tools | `tools/` here |

## FlyDSL fp8 attention (AITER, `pa_decode_pingpong`)

Opt-in knobs on top of AITER#8115's FlyDSL unified attention (`SGLANG_USE_AITER_FLYDSL_UNIFIED_ATTN=1`, page size 128):

| Knob | Kernel | 1M ms a layer c1 / c4 / c16 (MI355X) |
| --- | --- | --- |
| (fp8 KV, default) | v1: K dequantized in registers, V converted in LDS, bf16 MFMAs | 0.183 / 0.521 / 1.625 |
| `AITER_FLYDSL_FP8_QK=1` | v2a: fp8 Q, fp8 QK MFMAs | 0.152 / 0.387 / 1.323 |
| `+ AITER_FLYDSL_FP8_PV=3` | v2e: QK and P x V (MXFP8, per-row 32-token e8m0 scales) both on the 32x32x64 scale MFMA | **0.133 / 0.318 / 1.125** |
| `+ AITER_FLYDSL_FP8_PIPE=1` | v2f: software-pipelined tile loop (no gain; off) | 1.18-1.20 at c16 |

For reference: FlyDSL bf16 0.165 / 0.493 / 1.632, Triton fp8 (page 1) 0.82 / 2.04 / 7.33. Accuracy of v2e: rel. L2
error vs fp32 2.8 % on random inputs at every context; in the server: passkeys to 1M pass, gsm8k 0.917 (Triton 0.920),
multi-key NIAH at 1M 53 / 52 / 53 of 64 at c1 / c4 / c16 (Triton 52 / 52 / 53). Decode step at 1M (verify, ms):
c1 14.2 (Triton 23.6), c4 17.4 (40), c16 ~29-33 (95).

## Prefill: FlyDSL fp8 varlen attention (AITER `unified_attention_varlen.py`)

With an fp8 KV cache AITER's FlyDSL route declined every prefill (varlen) batch, so prefill attention ran on Triton
(460 ms a layer for a 32K chunk at a 1M prefix). The optimized varlen kernel now takes fp8 KV (dequantized, bf16
MFMAs) and, with `AITER_FLYDSL_FP8_VARLEN_MX=1`, fp8 QK + MXFP8 P x V on the 32x32x64 scale MFMA, l from an MFMA
with a ones operand, QK of the next tile before PV, scalar FMAs (packed FP32 stalled beside the sibling wave's MFMAs):
32K chunk at 1M 154 ms (2.25 PFLOP/s; Triton 459, FlyDSL bf16 215). Rel. L2 vs fp32 2.4-3.1 % (as decode v2e).
In the server (1M, c1): TTFT ~90 s -> **36 s** with the tuned prefill blockscale GEMM rows (qkv M 32K 1131 -> 579 us,
layer-0 MLP 2x); sanity / passkeys to 1M pass, NIAH 53 / 54 / 54 of 64, gsm8k 0.922.
ITT against the reference prefill run (random 1.04M prompts, OSL 1, c2 x 4): **26,327 vs 14,847 input tok/s, mean
TTFT 68.1 vs 122.5 s**. Decode at the reference decodepr points (E2E / 1023): c8 12.7 vs 13.8, c18 29.0 vs 33.5 ms.

## Hand asm -> FlyDSL: fp8 P codes without exp (prefill, `AITER_FLYDSL_FP8_VARLEN_EXPCODE=1`)

Edits of the prefill MX kernel's ISA (`tools/asm/vl/edits_vl.py` on `vl_base.s`, built with `tools/asm/build.sh`,
replayed with `tools/flydsl/replay/replay_any.py --hsaco`, checked with `ref_check.py`): scheduling edits gave nothing;
replacing v_exp_f32 + v_cvt_pk_fp8_f32 by y = S * 8c + (8 off + 55.655) -> v_cvt_pk_u8_f32 (the e4m3 code of 2^x is ~
8x + 56: Schraudolph's exp straight into fp8; l is an MFMA over the same codes) gave -13.6 %. Ported to FlyDSL
(-11.9 % on the kernel): 1M TTFT 35.7 -> 32.5 s, NIAH and gsm8k unchanged. In the decode verify kernel it pays on the level-4 path with l
from an MFMA over the codes (`AITER_FLYDSL_FP8_PV=4 AITER_FLYDSL_FP8_DEC_LSUM=mfma AITER_FLYDSL_FP8_DEC_ORDER=orig
AITER_FLYDSL_FP8_DEC_EXPCODE=1`): kernel -5.7 % at 1M c16, decode step -2.7 % (c4) / -5.3 % (c16), NIAH / gsm8k
unchanged (on level 3, whose l is a lane sum, decoding the codes costs what the exps cost).

## Decode notes (2026-12-10)

- `sglang/51-verify-seqused-once.patch`: the unified verify path recomputed `seq_lens + max_q_len` in every layer
  (and the FlyDSL wrapper re-copied it to int32 every layer): 2 kernels a layer less, step c1 / c4 / c16 -3 / -3.4 /
  -2 % (same node).
- `sglang/52-smallm-mimo-qkv.patch`: SGLang's gfx950 small-M fused-quant fp8 blockscale GEMM for MiMo's qkv_proj
  (N 3392, K 6144) at M <= 16: 8.3 us vs ~21 us (quant + GEMM); c1 step -5.9 %.
- MoE TP8 (`--expert-parallel-size 1`) instead of EP8: decode -4.4 % (c1), -2.9 % (c4), = (c16), prefill +3 %: for a
  decode-only server (as the reference decodepr run), not for aggregated serving at ISL 1M.
- Decode verify kernel variants `AITER_FLYDSL_FP8_PV=4` (v2g: MFMA row sum, pipelined order, switches
  `AITER_FLYDSL_FP8_DEC_LSUM`, `AITER_FLYDSL_FP8_DEC_ORDER`): correct, no gain; v2e stays.

## Plugin features (`hooks.py`, each off unless its flag is set)

- `SGL_MIMO_FUSED_FRONT_FP8=1` (with `SGLANG_ROCM_MIMO_FUSED_FRONT=1`): #44272's fused RoPE + V scale + KV insert also
  with an fp8 e4m3fn cache, for a stock SGLang (the `akd/mimo-v26-decode` SGLang branch makes it native). GPU test:
  `tests/test_front_fp8.py` (all pass; cache 97.8-100 % bit-exact, the rest one fp8 step apart).
- `SGL_MIMO_STEPTIME=1`: per-step GPU idle at step boundaries and host timings without a profiler (GPU events around
  `DFlashWorkerV2.forward_batch_generation`), CSV a rank under `$SGL_MIMO_STEPTIME_DIR`. Finding: the torch profiler
  creates ~1 ms host stalls a step on random ranks; unprofiled, the boundary idle is ~0.12 ms (<1 %).
- `SGL_MIMO_UA_FP8_HS=1`: AITER Triton unified attention head-split also with an fp8 cache (measured mixed; off).

Enable: `pip install -e .` here; the entry point `sgl_amd_mono_mimo_v26` loads `register()`; set the flags.

## Tools

- `tools/flydsl/test_fp8_pingpong.py`: acceptance test + 1M bench of the fp8 kernels (`--qk-fp8`, `--pv-mx` with
  `PV_MX_LEVEL`).
- `tools/flydsl/replay/`: capture one FlyDSL launch (code object cut from the AOT cache object, kernarg layout from its
  metadata) and replay it from a torch + HIP-only process (bit-identical), so rocprofv3 counters / ATT traces work
  (rocprofv3 aborts in processes that load FlyDSL / the pip ROCm SDK's LLVM; use the rocm/pytorch:rocm7.2.4 image,
  ATT needs rocprof-trace-decoder).
- `tools/flydsl/replay/{launch_shim.c,capture_any.py,replay_any.py}`: the generic form: an LD_PRELOAD shim dumps any
  HIP module launch's arguments and loaded code objects, the capture snapshots the launcher's tensors, the replay
  relocates pointers (outputs bit-identical on the varlen and decode kernels). `test_fp8_varlen.py`, `vl_time.py`,
  `dec_time.py`: prefill kernel test, timing drivers. `tools/bench/prefill_bench.py`: 1M TTFT (+ profiled prefill).
- `tools/asm/`: reassemble FlyDSL's final ISA (`build.sh`), hand edits as exact-text patches (`edits.py`), ATT summary
  (`attsum.py`).
- `tools/bench/`: `decode_bench.py` (ISL 1M decode bench, `--profile-modes gpu,nostack,full`), `niah.py` (multi-key
  NIAH at 1M, shared haystack prefix), `rank_skew.py`, `gpu_gaps.py`, `stallsum.py`, `trace_breakdown.py`.
