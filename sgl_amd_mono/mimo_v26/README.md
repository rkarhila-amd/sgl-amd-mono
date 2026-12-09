# MiMo-V2.6-Pro decode on MI355X (work in progress)

Long-context decode for MiMo-V2.6-Pro-RL on 8 x MI355X (TP8 EP8, fp8 KV cache, DFLASH 8 draft tokens, ISL up to 1M):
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
- `tools/asm/`: reassemble FlyDSL's final ISA (`build.sh`), hand edits as exact-text patches (`edits.py`), ATT summary
  (`attsum.py`).
- `tools/bench/`: `decode_bench.py` (ISL 1M decode bench, `--profile-modes gpu,nostack,full`), `niah.py` (multi-key
  NIAH at 1M, shared haystack prefix), `rank_skew.py`, `gpu_gaps.py`, `stallsum.py`, `trace_breakdown.py`.
