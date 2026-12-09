"""Hand edits of the MXFP8-PV kernel's ISA (mx_1.s = FlyDSL v2c ISA with the floor calls inlined), as exact-text
replacements so every variant is reproducible:  python3 edits.py  -> writes mx_2.s (A), mx_3.s (B), mx_4.s (A+B).

A  QK reorder (unmasked tile loop): chunk 1's four QK MFMAs issue before chunk 0's row max reads its scores, so the
   two `s_nop 10` (MFMA result -> VALU read) become one `s_nop 4`. Chunk 1's partial sums go to fresh v[216:223]
   (no MFMA operand still being read is overwritten); the kernel's VGPR count goes 215 -> 224 (still 2 waves a SIMD).
B  Row max across the 4 lane groups: the compiler builds each xor shuffle from a permlane swap + compare + select
   (7 VALU + 2 s_nop). For a max, both swapped copies together hold the pair: `v_permlane16_swap a, b` on two copies
   of x leaves the two rows of each pair split over a and b, so max(a, b) is the pair max in every lane (same for
   permlane32_swap). 4 VALU a reduction, 4 reductions a tile. Bit-identical (max is exact).
"""
from pathlib import Path

HERE = Path(__file__).parent
T = "\t"
MF = "v_mfma_scale_f32_16x16x128_f8f6f4"
SC = "v165, v165 op_sel_hi:[0,0,0]"


def lines(*xs):
    return "".join(T + x + "\n" for x in xs)


A_OLD = lines(
    "s_waitcnt lgkmcnt(3)",
    f"{MF} v[144:147], v[4:11], v[20:27], v[140:143], {SC}",
    f"{MF} v[140:143], v[4:11], v[36:43], v[148:151], {SC}",
    "s_nop 10",
    "v_max_f32_e32 v0, v145, v145",
    "v_max_f32_e32 v4, v144, v144",
    "v_max_f32_e32 v0, v4, v0",
    "v_max3_f32 v0, v0, v146, v147",
    "s_waitcnt lgkmcnt(1)",
    f"{MF} v[4:7], v[202:209], v[12:19], 0, {SC}",
    "v_max_f32_e32 v9, v141, v141",
    "v_max_f32_e32 v10, v140, v140",
    "v_max_f32_e32 v9, v10, v9",
    "v_max3_f32 v9, v9, v142, v143",
    f"{MF} v[202:205], v[202:209], v[28:35], 0, {SC}",
    "s_waitcnt lgkmcnt(0)",
    f"{MF} v[148:151], v[194:201], v[20:27], v[4:7], {SC}",
    f"{MF} v[4:7], v[194:201], v[36:43], v[202:205], {SC}",
    "s_nop 10",
)
A_NEW = lines(
    "s_waitcnt lgkmcnt(3)",
    f"{MF} v[144:147], v[4:11], v[20:27], v[140:143], {SC}",
    f"{MF} v[140:143], v[4:11], v[36:43], v[148:151], {SC}",
    "s_waitcnt lgkmcnt(1) ; akd A: chunk 1 QK before chunk 0's max",
    f"{MF} v[216:219], v[202:209], v[12:19], 0, {SC}",
    f"{MF} v[220:223], v[202:209], v[28:35], 0, {SC}",
    "s_waitcnt lgkmcnt(0)",
    f"{MF} v[148:151], v[194:201], v[20:27], v[216:219], {SC}",
    f"{MF} v[4:7], v[194:201], v[36:43], v[220:223], {SC}",
    "v_max_f32_e32 v0, v145, v145",
    "v_max_f32_e32 v10, v144, v144",
    "v_max_f32_e32 v0, v10, v0",
    "v_max3_f32 v0, v0, v146, v147",
    "v_max_f32_e32 v9, v141, v141",
    "v_max_f32_e32 v10, v140, v140",
    "v_max_f32_e32 v9, v10, v9",
    "v_max3_f32 v9, v9, v142, v143",
    "s_nop 4 ; akd A: 8 VALU + 5 wait states >= the 11 after the last MFMA",
)
A_VGPR = [
    ("\t\t.amdhsa_next_free_vgpr 215\n", "\t\t.amdhsa_next_free_vgpr 224\n"),
    ("\t\t.amdhsa_accum_offset 216\n", "\t\t.amdhsa_accum_offset 224\n"),
    ("num_vgpr, max(215,", "num_vgpr, max(224,"),
    ("    .vgpr_count:     215\n", "    .vgpr_count:     224\n"),
]


B_OLD = lines(
    "v_mov_b32_e32 v0, v10",
    "v_mov_b32_e32 v9, v10",
    "s_nop 1",
    "v_permlane16_swap_b32_e32 v0, v9",
    "v_cmp_eq_u32_e32 vcc, v0, v10",
    "s_nop 1",
    "v_cndmask_b32_e32 v0, v0, v9, vcc",
    "v_max_f32_e32 v0, v0, v0",
    "v_max_f32_e32 v0, v10, v0",
    "v_mov_b32_e32 v9, v0",
    "v_mov_b32_e32 v44, v0",
    "s_nop 1",
    "v_permlane32_swap_b32_e32 v9, v44",
    "v_cmp_eq_u32_e32 vcc, v9, v0",
    "s_nop 1",
    "v_cndmask_b32_e32 v9, v9, v44, vcc",
    "v_max_f32_e32 v9, v9, v9",
    "v_max_f32_e32 v0, v0, v9",
    "v_mov_b32_e32 v9, v11",
    "v_mov_b32_e32 v44, v11",
    "s_nop 1",
    "v_permlane16_swap_b32_e32 v9, v44",
    "v_cmp_eq_u32_e32 vcc, v9, v11",
    "s_nop 1",
    "v_cndmask_b32_e32 v9, v9, v44, vcc",
    "v_max_f32_e32 v9, v9, v9",
    "v_max_f32_e32 v9, v11, v9",
    "v_mov_b32_e32 v44, v9",
    "v_mov_b32_e32 v45, v9",
    "s_nop 1",
    "v_permlane32_swap_b32_e32 v44, v45",
    "v_cmp_eq_u32_e32 vcc, v44, v9",
    "s_nop 1",
    "v_cndmask_b32_e32 v44, v44, v45, vcc",
    "v_max_f32_e32 v44, v44, v44",
    "v_max_f32_e32 v9, v9, v44",
)
# m0 (lane max v10 -> row max v0) and m1 (v11 -> v9) interleaved: independent chains, so no s_nop between them
B_NEW = lines(
    "v_mov_b32_e32 v0, v10 ; akd B: max of both permlane-swapped copies",
    "v_mov_b32_e32 v9, v10",
    "v_mov_b32_e32 v44, v11",
    "v_mov_b32_e32 v45, v11",
    "s_nop 1",
    "v_permlane16_swap_b32_e32 v0, v9",
    "v_permlane16_swap_b32_e32 v44, v45",
    "v_max_f32_e32 v0, v0, v9",
    "v_max_f32_e32 v44, v44, v45",
    "v_mov_b32_e32 v9, v0",
    "v_mov_b32_e32 v45, v44",
    "s_nop 1",
    "v_permlane32_swap_b32_e32 v0, v9",
    "v_permlane32_swap_b32_e32 v44, v45",
    "v_max_f32_e32 v0, v0, v9",
    "v_max_f32_e32 v9, v44, v45",
)


PV_FIRST = f"\t{MF} v[136:139], v[68:75], v[52:59], v[136:139], v165, v10 op_sel_hi:[0,0,0]\n"
LOOP_HEAD = ".LBB2_10:\n"
LOOP_END = "\ts_cbranch_vccz .LBB2_19\n"
QK_END = "\ts_nop 10\n\tv_max3_f32 v0, v0, v148, v149\n"   # after chunk 1's QK MFMAs (no edit A)


def prio(at, level, before=True, note=""):
    ins = f"\ts_setprio {level} ; akd C{note}\n"
    return (at, ins + at) if before else (at, at + ins)


# C: s_setprio ping-pong (the two waves of a SIMD run the same phase: MFMA + VALU ~ add up)
C_PV = [prio(PV_FIRST, 3, note=": PV MFMAs high"), prio(LOOP_END, 0, note=": end of tile")]
C_QK = [prio(LOOP_HEAD, 3, before=False, note=": QK MFMAs high"), prio(QK_END, 0, note=": softmax normal")]
C_VALU = [prio(QK_END, 3, note=": softmax high"), prio(PV_FIRST, 0, note=": PV normal")]


def apply(src, edits):
    for old, new in edits:
        n = src.count(old)
        assert n >= 1, f"edit target not found: {old[:80]!r}"
        src = src.replace(old, new, 1)  # first occurrence = the unmasked tile loop
    return src


def main():
    base = (HERE / "mx_1.s").read_text()
    a = [(A_OLD, A_NEW)] + A_VGPR
    b = [(B_OLD, B_NEW)]
    for name, edits in (("mx_2", a), ("mx_3", b), ("mx_4", a + b), ("mx_5", b + C_PV), ("mx_6", b + C_QK + C_PV),
                        ("mx_7", b + C_VALU)):
        (HERE / f"{name}.s").write_text(apply(base, edits))
        print(f"wrote {name}.s")


if __name__ == "__main__":
    main()
