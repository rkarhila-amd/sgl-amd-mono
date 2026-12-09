# gfx950 asm for the MiMo fp8 attention kernel

Workflow (all on the HIP-only replay, `mimo/flydsl/replay`):

1. Baseline: FlyDSL's final ISA of the kernel (`FLYDSL_DEBUG_DUMP_ASM=1`, file `17_final_isa.s`), reassembled with
   `build.sh` and replayed against a capture: `replay.py <capture> --hsaco k.hsaco` must give IDENTICAL outputs
   (phase0 step `asmrt`).
2. Edit the hot tile loop by hand in a copy (`pingpong_qk8_<n>.s`), rebuild, replay: outputs IDENTICAL (or within
   the fp32 reordering tolerance, if the edit reorders accumulations), time, ATT trace (`repatt`).
3. Ship: the hsaco is loaded instead of the FlyDSL compile for the same specialization (later: plugin hook).

Targets from the ATT trace of v2a (LOG.md, 2026-12-09): two s_barriers a tile (18 % of loop latency), LDS read ->
fp8 QK MFMA without software pipelining (MFMA dependency stalls + lgkm waits ~19 %), hazard s_nop 10 x2 (4 %).
