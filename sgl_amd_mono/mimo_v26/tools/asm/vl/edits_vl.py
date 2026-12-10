"""Hand edits of the prefill varlen MX v4 kernel (vl_base.s = FlyDSL's final ISA of `..._mx32_v4`), reproducible:
    python3 edits_vl.py      -> writes vl_<n>.s for every edit set in VARIANTS

E1  Row max: FlyDSL / LLVM emits the 32-score lane max as one serial chain (3 v_max + 15 v_max3 into v148, each
    waiting for the previous). Replace it by four independent chains (v148..v151: free here; they hold the packed P
    only from the end of the softmax until the previous MFMA phase has consumed it) and a 2-step combine: dependency
    depth 17 -> 6. Max is exact, so the result is bit-identical. The SALU lines interleaved with the chain stay where
    they were (relative order kept).
E2  fp8 packing order: each run of 8 independent v_cvt_pk_fp8_f32 is reordered so it consumes the exps in the order
    they were issued (the compiler's order starts with the last-issued exps and waits for them). Same instructions.
E3  Interleave the 16 v_exp_f32 of the first half with the 16 v_fma_f32 of the second half (disjoint registers), so
    the FMA issue fills the exp latency / issue gaps. Same instructions.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
T = "\t"

CHAIN_START = "v_max_f32_e32 v148, v82, v82"
CHAIN_END = "v_max3_f32 v148, v148, v112, v113"
TREE = [
    "v_max3_f32 v148, v82, v83, v84",
    "v_max3_f32 v149, v91, v92, v93",
    "v_max3_f32 v150, v100, v101, v102",
    "v_max3_f32 v151, v107, v108, v109",
    "v_max3_f32 v148, v148, v85, v86",
    "v_max3_f32 v149, v149, v94, v95",
    "v_max3_f32 v150, v150, v103, v104",
    "v_max3_f32 v151, v151, v110, v111",
    "v_max3_f32 v148, v148, v87, v88",
    "v_max3_f32 v149, v149, v96, v97",
    "v_max3_f32 v150, v150, v105, v106",
    "v_max3_f32 v151, v151, v112, v113",
    "v_max3_f32 v148, v148, v89, v90",
    "v_max3_f32 v149, v149, v98, v99",
    "v_max3_f32 v148, v148, v149, v150",
    "v_max_f32_e32 v148, v148, v151",
]


def e1(lines):
    out, i, n = [], 0, 0
    while i < len(lines):
        if lines[i].strip() == CHAIN_START:
            j = i
            while lines[j].strip() != CHAIN_END:
                j += 1
            block = lines[i:j + 1]
            chain = [l for l in block if re.match(r"\s*v_max(3)?_f32", l)]
            other = [l for l in block if not re.match(r"\s*v_max(3)?_f32", l)]
            assert len(chain) == 18, len(chain)
            for l in other:  # nothing else may touch the tree's registers
                assert not re.search(r"\bv(149|150|151)\b", l), l
            out += [T + x for x in TREE] + other
            i, n = j + 1, n + 1
        else:
            out.append(lines[i])
            i += 1
    return out, n


def _regs(operands):
    out = set()
    for m in re.finditer(r"v\[(\d+):(\d+)\]|v(\d+)", operands):
        if m.group(3):
            out.add(int(m.group(3)))
        else:
            out.update(range(int(m.group(1)), int(m.group(2)) + 1))
    return out


def _dst_src(line):
    ins = line.strip()
    op, _, rest = ins.partition(" ")
    ops = [o.strip() for o in rest.split(",")]
    return op, _regs(ops[0]) if ops else set(), _regs(",".join(ops[1:]))


def e2(lines):
    out = list(lines)
    i, n = 0, 0
    while i < len(out):
        if out[i].strip().startswith("v_cvt_pk_fp8_f32"):
            j = i
            while j < len(out) and out[j].strip().startswith("v_cvt_pk_fp8_f32"):
                j += 1
            run = out[i:j]
            dsts = [tuple(sorted(_dst_src(l)[1])) for l in run]
            if len(run) == 8 and len(set(dsts)) == 8:
                def last_write(l):
                    _, _, src = _dst_src(l)
                    for k in range(i - 1, max(0, i - 200), -1):
                        if out[k].strip().startswith("v_") and _dst_src(out[k])[1] & src:
                            return k
                    return -1
                new = sorted(run, key=last_write)
                if new != run:
                    out[i:j] = new
                    n += 1
            i = j
        else:
            i += 1
    return out, n


def e3(lines):
    out, i, n = [], 0, 0
    while i < len(lines):
        if lines[i].strip().startswith("v_exp_f32") and all(
                lines[i + k].strip().startswith("v_exp_f32") for k in range(16)):
            exps = lines[i:i + 16]
            j = i + 16
            mid = []
            while not lines[j].strip().startswith("v_"):
                mid.append(lines[j]); j += 1
            fmas = lines[j:j + 16]
            if all(l.strip().startswith(("v_fma_f32", "v_fmac_f32")) for l in fmas):
                ew = set().union(*[_dst_src(l)[1] for l in exps])
                fr = set().union(*[_dst_src(l)[1] | _dst_src(l)[2] for l in fmas])
                if not (ew & fr):
                    inter = [x for pair in zip(exps, fmas) for x in pair]
                    out += inter + mid
                    i, n = j + 16, n + 1
                    continue
        out.append(lines[i]); i += 1
    return out, n


VARIANTS = {"vl_1": [e1], "vl_2": [e1, e2], "vl_3": [e1, e2, e3]}


def main():
    base = (HERE / "vl_base.s").read_text().splitlines()
    for name, edits in VARIANTS.items():
        lines = list(base)
        for e in edits:
            lines, n = e(lines)
            print(f"{name}: {e.__name__} applied at {n} places", file=sys.stderr)
        (HERE / f"{name}.s").write_text("\n".join(lines) + "\n")


# Timing-only ablations (wrong outputs on purpose), written by hand-run snippets into vl_x_*.s:
#   vl_x_noexp: every v_exp_f32_e32 -> v_mov_b32_e32 (cost of the transcendental exps)
#   vl_x_nocvt: every v_cvt_pk_fp8_f32 -> v_mov_b32_e32 of its first source (cost of the fp8 packing)


# ---- E4 / E5: fp8 P codes without v_exp / v_cvt_pk_fp8 (numerics change: piecewise-linear 2^x) ----
# P = 2^x with x = S * c + off, and the e4m3 code of 2^x is ~ 8x + 56 (exponent + 7 in bits 3..6, the mantissa a
# linear stand-in for 8 * (2^frac - 1)): Schraudolph's exp, straight into fp8. l comes from an MFMA over the same codes,
# so a uniform bias cancels. x < 7 + 1 by the per-tile MX scale, so codes stay <= 120 (< 0x7e = 448, never NaN).
# E4: z = S * (8c) + (8 off + 56 + 2^23) rounds the code into z's low byte; v_max(z, 2^23) clamps tiny P to code 0;
#     v_perm_b32 x3 packs 4 codes into a dword.  E5: y = S * (8c) + (8 off + 56); v_cvt_pk_u8_f32 (round, clamp, byte
#     insert) x4 a dword.  Constants in v231.. (the kernel used up to v230), set at kernel entry; VGPR count 231 -> 240.
KENTRY = "pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4:"
C8, OFF8, K8, KOFF, KCLAMP, SEL1, SEL2, K56 = "v231", "v232", "v233", "v234", "v235", "v236", "v237", "v238"
CONSTS = [f"v_mov_b32_e32 {K8}, 0x41000000",        # 8.0
          f"v_mov_b32_e32 {KOFF}, 0x4b000038",      # 2^23 + 56
          f"v_mov_b32_e32 {KCLAMP}, 0x4b000000",    # 2^23
          f"v_mov_b32_e32 {SEL1}, 0x0c0c0400",      # perm: [S1.b0, S0.b0, 0, 0]
          f"v_mov_b32_e32 {SEL2}, 0x05040100",      # perm: [S1.b0, S1.b1, S0.b0, S0.b1]
          f"v_mov_b32_e32 {K56}, 0x42600000"]       # 56.0


def _ops(l):
    op, _, rest = l.strip().partition(" ")
    return op, [o.strip() for o in rest.split(",")]


def _fp8_codes(lines, mode):
    out, i, n = [], 0, 0
    while i < len(lines):
        if lines[i].strip() == KENTRY:
            out += [lines[i]] + [T + c for c in CONSTS]; i += 1; continue
        if lines[i].strip() != "v_add_f32_e32 v203, v193, v148":
            out.append(lines[i]); i += 1; continue
        # region: up to the 16th v_cvt_pk_fp8_f32
        j, cvts = i + 1, 0
        while cvts < 16:
            if lines[j].strip().startswith("v_cvt_pk_fp8_f32"):
                cvts += 1
            j += 1
        region = lines[i + 1:j]
        xsrc = {}          # x register -> score register (in-place fma; the fmac computes S113's x into v203)
        exp1, exp2, cur = {}, {}, None
        low, high = {}, {}
        keep = []
        for l in region:
            op, a = _ops(l)
            if op == "v_fma_f32":
                assert a[0] == a[1] and a[2] == "v195" and a[3] == "v203", l
                xsrc[a[0]] = a[1]
            elif op == "v_fmac_f32_e32":
                assert a == ["v203", "v113", "v195"], l
                xsrc["v203"] = "v113"
            elif op == "v_exp_f32_e32":
                (exp1 if not low else exp2)[a[0]] = a[1]
            elif op == "v_cvt_pk_fp8_f32":
                if "op_sel" in l:
                    high[a[0]] = (a[1], a[2].split()[0])
                else:
                    low[a[0]] = (a[1], a[2])
            elif op.startswith("s_") or op.startswith(";;"):
                keep.append(l)
            else:
                raise AssertionError(f"unexpected in softmax region: {l}")
        assert len(xsrc) == 32 and len(exp1) == 16 and len(exp2) == 16 and len(low) == 8 and len(high) == 8
        new = [lines[i], f"v_mul_f32_e32 {C8}, v195, {K8}"]
        new.append(f"v_fma_f32 {OFF8}, v203, {K8}, {KOFF}" if mode == "perm" else f"v_fma_f32 {OFF8}, v203, {K8}, {K56}")
        scores = sorted(set(xsrc.values()), key=lambda r: int(r[1:]))
        new += [f"v_fma_f32 {s}, {s}, {C8}, {OFF8}" for s in scores]
        if mode == "perm":
            new += [f"v_max_f32_e32 {s}, {s}, {KCLAMP}" for s in scores]
        for d in sorted(low, key=lambda r: int(r[1:])):
            b = [xsrc[exp1[low[d][0]]], xsrc[exp1[low[d][1]]], xsrc[exp2[high[d][0]]], xsrc[exp2[high[d][1]]]]
            if mode == "perm":
                new += [f"v_perm_b32 {b[0]}, {b[1]}, {b[0]}, {SEL1}", f"v_perm_b32 {b[2]}, {b[3]}, {b[2]}, {SEL1}",
                        f"v_perm_b32 {d}, {b[2]}, {b[0]}, {SEL2}"]
            else:
                new += [f"v_cvt_pk_u8_f32 {d}, {b[0]}, 0, 0", f"v_cvt_pk_u8_f32 {d}, {b[1]}, 1, {d}",
                        f"v_cvt_pk_u8_f32 {d}, {b[2]}, 2, {d}", f"v_cvt_pk_u8_f32 {d}, {b[3]}, 3, {d}"]
        out += [new[0]] + [T + x for x in new[1:]] + keep
        i, n = j, n + 1
    return out, n


def _vgprs(lines):
    return [l.replace(".amdhsa_next_free_vgpr 231", ".amdhsa_next_free_vgpr 240")
             .replace(".amdhsa_accum_offset 232", ".amdhsa_accum_offset 240")
             .replace(".vgpr_count:     231", ".vgpr_count:     240") for l in lines]


def e4(lines):
    out, n = _fp8_codes(lines, "perm")
    return _vgprs(out), n


def e5(lines):
    out, n = _fp8_codes(lines, "cvtu8")
    return _vgprs(out), n


def e6(lines):
    """E5 with the code offset 55.655 instead of 56: centres the linear stand-in's error (8 * (2^f - 1) vs 8f differs
    by 0 .. 0.69 code units) to about +-0.35, so the code rounds to the nearer fp8 value more often."""
    out, n = _fp8_codes(lines, "cvtu8")
    out = [l.replace(f"v_mov_b32_e32 {K56}, 0x42600000", f"v_mov_b32_e32 {K56}, 0x425e9eb8") for l in out]
    return _vgprs(out), n


VARIANTS.update({"vl_4": [e4], "vl_5": [e5], "vl_6": [e6]})



# ---- E8: MFMA phase schedule (on top of E6) ----
# After E6 the MFMA phase (~860 cycles a tile; 11 MFMAs x 64 = 704 floor) is the critical one. Its V^T reads reuse the
# registers of the K reads, so they only start after the QK MFMAs and the first PV MFMA waits ~64 cycles on lgkmcnt.
# New order (only the 4 main-loop segments with nothing but DS reads, waits and MFMAs): K reads, the first two V groups
# into v240..v255 (free), QK0..QK3, then the 3rd V group into the registers QK3 just read; PV0, QK4, the 4th V group
# into QK4's registers; PV1, QK5, PV2, PV3, l. Each V group stays paired with its accumulator. The lgkmcnt waits are
# recomputed from the new order (DS reads complete in order). VGPR count -> 256.
def _parse_seg(seg):
    reads, mfmas = [], []
    for l in seg:
        op, a = _ops(l)
        if op.startswith("ds_read"):
            reads.append({"line": l, "op": op, "dst": _regs(a[0])})
        elif op.startswith("v_mfma"):
            mfmas.append({"line": l, "dst": _regs(a[0]), "A": _regs(a[1]), "B": _regs(a[2]), "srcA": a[1]})
        elif op != "s_waitcnt":
            raise AssertionError(l)
    return reads, mfmas


def _schedule(reads, mfmas):
    P = _regs("v[148:155]")
    qk = [m for m in mfmas if m["B"] != P]
    pv = [m for m in mfmas if m["B"] == P and m["A"] != _regs("v[116:123]")]
    lm = [m for m in mfmas if m["A"] == _regs("v[116:123]")]
    assert len(qk) == 6 and len(pv) == 4 and len(lm) == 1
    # V groups: the 4 tr8 reads that last wrote each PV MFMA's A registers before it (original order)
    order = []
    for l in reads + []:
        pass
    seq = []  # original interleaving to find producers
    ri = mi = 0
    # rebuild original sequence from the line order recorded by the caller
    return qk, pv, lm


def e8(lines):
    out = list(lines)
    n = 0
    i = 0
    while i < len(out):
        if out[i].strip() != "s_setprio 1":
            i += 1; continue
        j = i + 1
        while out[j].strip() != "s_setprio 0":
            j += 1
        seg = out[i + 1:j]
        ops = {_ops(l)[0] for l in seg}
        if not ops <= {"ds_read_b128", "ds_read_b64_tr_b8", "s_waitcnt", "v_mfma_scale_f32_32x32x64_f8f6f4"}:
            i = j; continue
        # original sequence with producers
        P = _regs("v[148:155]"); ONES = _regs("v[116:123]")
        last_w = {}  # reg -> read index
        reads, items = [], []
        for l in seg:
            op, a = _ops(l)
            if op.startswith("ds_read"):
                r = {"line": l, "op": op, "dst": _regs(a[0]), "args": a}
                for x in r["dst"]:
                    last_w[x] = len(reads)
                reads.append(r)
            elif op.startswith("v_mfma"):
                A = _regs(a[1]); B = _regs(a[2])
                kind = "qk" if B != P else ("l" if A == ONES else "pv")
                prod = sorted({last_w[x] for x in A if x in last_w}) if kind == "pv" else []
                items.append({"line": l, "kind": kind, "A": A, "args": a, "prod": prod})
        qk = [m for m in items if m["kind"] == "qk"]
        pv = [m for m in items if m["kind"] == "pv"]
        lm = [m for m in items if m["kind"] == "l"]
        kreads = [r for r in reads if r["op"] == "ds_read_b128"]
        vgroups = [[reads[k] for k in m["prod"]] for m in pv]
        assert len(qk) == 6 and len(pv) == 4 and len(lm) == 1 and all(len(g) == 4 for g in vgroups), \
            (len(qk), len(pv), len(lm), [len(g) for g in vgroups])
        # QK MFMA -> the K reads it needs (by register)
        def kneeds(m):
            return [k for k, r in enumerate(kreads) if r["dst"] & m["A"]]
        # new registers for the V groups: g0 -> v[240:247], g1 -> v[248:255], g2 -> qk[3].A, g3 -> qk[4].A
        def regs8(base):
            return [f"v[{base + 2 * t}:{base + 2 * t + 1}]" for t in range(4)]
        def a_base(m):
            return min(m["A"])
        targets = [regs8(240), regs8(248), regs8(a_base(qk[3])), regs8(a_base(qk[4]))]
        def retarget(g, t):
            res = []
            for r, d in zip(sorted(g, key=lambda r: min(r["dst"])), t):
                res.append(T + r["op"] + " " + ", ".join([d] + r["args"][1:]))
            return res
        def pv_line(m, t):
            a = list(m["args"]); a[1] = f"v[{int(t[0][2:].split(':')[0])}:{int(t[0][2:].split(':')[0]) + 7}]"
            return T + "v_mfma_scale_f32_32x32x64_f8f6f4 " + ", ".join(a)
        # emission with lgkm accounting: each emitted read gets an index; an MFMA waits for its reads
        new, issued, done = [], 0, 0
        def emit_read(line):
            nonlocal issued
            new.append(line); issued += 1
            return issued - 1
        def wait_for(idx):
            nonlocal done
            if idx is None or idx < done:
                return
            cnt = issued - (idx + 1)
            new.append(T + f"s_waitcnt lgkmcnt({min(cnt, 15)})")
            done = idx + 1 if cnt <= 15 else done
        kidx = {}
        # K reads of QK0..QK2 (S0), V g0, K reads of QK3..QK5 (S1), V g1
        s0 = sorted({k for m in qk[:3] for k in kneeds(m)})
        s1 = sorted({k for m in qk[3:] for k in kneeds(m)})
        assert len(s0) == 6 and len(s1) == 6
        for k in s0:
            kidx[k] = emit_read(kreads[k]["line"])
        vidx = {0: [emit_read(l) for l in retarget(vgroups[0], targets[0])]}
        for k in s1:
            kidx[k] = emit_read(kreads[k]["line"])
        vidx[1] = [emit_read(l) for l in retarget(vgroups[1], targets[1])]
        def qk_emit(m):
            wait_for(max(kidx[k] for k in kneeds(m)))
            new.append(m["line"])
        for m in qk[:4]:
            qk_emit(m)
        vidx[2] = [emit_read(l) for l in retarget(vgroups[2], targets[2])]
        wait_for(max(vidx[0])); new.append(pv_line(pv[0], targets[0]))
        qk_emit(qk[4])
        vidx[3] = [emit_read(l) for l in retarget(vgroups[3], targets[3])]
        wait_for(max(vidx[1])); new.append(pv_line(pv[1], targets[1]))
        qk_emit(qk[5])
        wait_for(max(vidx[2])); new.append(pv_line(pv[2], targets[2]))
        wait_for(max(vidx[3])); new.append(pv_line(pv[3], targets[3]))
        new.append(lm[0]["line"])
        out[i + 1:j] = new
        n += 1
        i = i + 1 + len(new)
    out = [l.replace(".amdhsa_next_free_vgpr 240", ".amdhsa_next_free_vgpr 256")
             .replace(".amdhsa_accum_offset 240", ".amdhsa_accum_offset 256")
             .replace(".vgpr_count:     240", ".vgpr_count:     256") for l in out]
    return out, n


VARIANTS.update({"vl_8": [e6, e8]})


def _rewait(seg):
    """Drop the segment's s_waitcnt lgkmcnt and insert the minimal ones (DS reads complete in order): an MFMA waits
    for the last read that wrote one of its A / B registers."""
    body = [l for l in seg if _ops(l)[0] != "s_waitcnt"]
    out, last_w, issued, done = [], {}, 0, 0
    for l in body:
        op, a = _ops(l)
        if op.startswith("ds_read"):
            for x in _regs(a[0]):
                last_w[x] = issued
            issued += 1
        elif op.startswith("v_mfma"):
            need = [last_w[x] for x in (_regs(a[1]) | _regs(a[2])) if x in last_w]
            if need and max(need) >= done:
                cnt = issued - (max(need) + 1)
                out.append(T + f"s_waitcnt lgkmcnt({min(cnt, 15)})")
                if cnt <= 15:
                    done = max(need) + 1
        out.append(l)
    return out


def e8b(lines):
    """Only the first PV MFMA's V^T reads move to the start of the MFMA phase, into v240..v247; order otherwise as
    before; waits recomputed."""
    out = list(lines)
    n, i = 0, 0
    P = _regs("v[148:155]"); ONES = _regs("v[116:123]")
    while i < len(out):
        if out[i].strip() != "s_setprio 1":
            i += 1; continue
        j = i + 1
        while out[j].strip() != "s_setprio 0":
            j += 1
        seg = out[i + 1:j]
        if not {_ops(l)[0] for l in seg} <= {"ds_read_b128", "ds_read_b64_tr_b8", "s_waitcnt",
                                              "v_mfma_scale_f32_32x32x64_f8f6f4"}:
            i = j; continue
        last_w, first_pv, reads_idx = {}, None, []
        for k, l in enumerate(seg):
            op, a = _ops(l)
            if op.startswith("ds_read"):
                for x in _regs(a[0]):
                    last_w[x] = k
            elif op.startswith("v_mfma") and _regs(a[2]) == P and _regs(a[1]) != ONES:
                first_pv = k
                grp = sorted({last_w[x] for x in _regs(a[1])})
                break
        assert len(grp) == 4
        moved = []
        for t, k in enumerate(grp):
            op, a = _ops(seg[k])
            moved.append(T + op + " " + ", ".join([f"v[{240 + 2 * t}:{241 + 2 * t}]"] + a[1:]))
        op, a = _ops(seg[first_pv]); a[1] = "v[240:247]"
        pvl = T + op + " " + ", ".join(a)
        rest = [l for k, l in enumerate(seg) if k not in grp]
        rest[rest.index(seg[first_pv])] = pvl
        # after the 6th K read (S0's operands)
        kpos = [k for k, l in enumerate(rest) if _ops(l)[0] == "ds_read_b128"][5]
        new = _rewait(rest[:kpos + 1] + moved + rest[kpos + 1:])
        out[i + 1:j] = new
        n += 1
        i = i + 1 + len(new)
    out = [l.replace(".amdhsa_next_free_vgpr 240", ".amdhsa_next_free_vgpr 248")
             .replace(".amdhsa_accum_offset 240", ".amdhsa_accum_offset 248")
             .replace(".vgpr_count:     240", ".vgpr_count:     248") for l in out]
    return out, n


def r256(lines):
    """VGPR count 240 -> 256 only (no code change): does the register count alone cost anything?"""
    return [l.replace(".amdhsa_next_free_vgpr 240", ".amdhsa_next_free_vgpr 256")
             .replace(".amdhsa_accum_offset 240", ".amdhsa_accum_offset 256")
             .replace(".vgpr_count:     240", ".vgpr_count:     256") for l in lines], 1


VARIANTS.update({"vl_8b": [e6, e8b], "vl_6r": [e6, r256]})

if __name__ == "__main__":
    main()
