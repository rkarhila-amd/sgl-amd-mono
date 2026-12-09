"""GPU test of sgl_mimo's fused front for an fp8 KV cache (hooks.fused_front_fp8: sglang#44272's fused RoPE + V scale
+ K/V cache insert, launcher widened to fp8 e4m3fn caches). Reference as in sglang's test_mimo_fused_rope_cache.py;
fp8 cache contents compared dequantized (kernel converts from fp32, the reference from bf16: <= 1 fp8 step apart).
    SGLANG_ROCM_MIMO_FUSED_FRONT=1 python3 test_front_fp8.py
"""
import os
import sys
import types

import torch

os.environ["SGLANG_ROCM_MIMO_FUSED_FRONT"] = "1"
from sgl_amd_mono.mimo_v26.hooks import fused_front_fp8  # noqa: E402

FP8 = torch.float8_e4m3fn
fails = 0


def check(name, ok, **kw):
    global fails
    fails += not ok
    print(f"{'PASS' if ok else 'FAIL'} {name} {kw}", flush=True)


def reference(q, k, v, positions, cos_sin, v_scale):
    qe, ke = q.clone(), k.clone()
    ve = (v.float() * v_scale).bfloat16()
    cos, sin = cos_sin.index_select(0, positions).chunk(2, dim=-1)
    for t in (qe, ke):
        view = t.view(t.shape[0], -1, 192)
        a, b = view[..., :32].float(), view[..., 32:64].float()
        view[..., :32] = (a * cos[:, None] - b * sin[:, None]).bfloat16()
        view[..., 32:64] = (b * cos[:, None] + a * sin[:, None]).bfloat16()
    return qe, ke, ve


torch.manual_seed(0)
PAGE = 128
for m in (1, 4, 8, 32, 64, 128):
    for kscale, vscale_c, v_scale in ((1.0, 1.0, 1.0), (0.5, 2.0, 0.612)):
        q = torch.randn(m, 16, 192, device="cuda", dtype=torch.bfloat16)
        k = torch.randn(m, 1, 192, device="cuda", dtype=torch.bfloat16) * 3
        v = torch.randn(m, 1, 128, device="cuda", dtype=torch.bfloat16)
        positions = torch.randint(0, 4096, (m,), device="cuda")
        nblk = 64
        slots = torch.randperm(nblk * PAGE, device="cuda")[:m]
        angles = torch.randn(4096, 32, device="cuda")
        cos_sin = torch.cat((torch.cos(angles), torch.sin(angles)), -1)
        kc = torch.zeros(nblk, PAGE, 1, 192, device="cuda", dtype=FP8)
        vc = torch.zeros(nblk, PAGE, 1, 128, device="cuda", dtype=FP8)
        rot = types.SimpleNamespace(head_size=192, rotary_dim=64, is_neox_style=True, cos_sin_cache=cos_sin)
        args = {"k_scale": torch.full((), kscale, device="cuda"), "v_scale": torch.full((), vscale_c, device="cuda"),
                "key_cache": kc, "value_cache": vc, "slot_mapping": slots, "swa_slot_mapping": None}
        qe, ke, ve = reference(q, k, v, positions, cos_sin, v_scale)
        qi, ki, vi = q.clone(), k.clone(), v.clone()
        ran = fused_front_fp8(qi.view(m, -1), ki.view(m, -1), vi.view(m, -1), positions, rot, v_scale, args)
        torch.cuda.synchronize()
        tag = f"m{m} kscale {kscale} vscale {vscale_c} v_scale {v_scale}"
        if not ran:
            check(f"dispatch {tag}", False)
            continue
        dq = (qi.float() - qe.float()).abs().max().item()
        dk = (ki.float() - ke.float()).abs().max().item()
        dv = (vi.float() - ve.float()).abs().max().item()
        check(f"q/k/v {tag}", dq <= 1e-2 and dk <= 1e-2 and dv <= 1e-2, dq=dq, dk=dk, dv=dv)
        blk, pg = slots // PAGE, slots % PAGE
        kcache = kc[blk, pg].float() * kscale
        vcache = vc[blk, pg].float() * vscale_c
        kref = (ke.float() / kscale).to(FP8).float() * kscale
        vref = (ve.float() / vscale_c).to(FP8).float() * vscale_c
        # one e4m3 step: relative 2^-3 of the value (plus an absolute floor for tiny values)
        tolk = (kref.abs() * 0.13 + 1e-2 * kscale)
        tolv = (vref.abs() * 0.13 + 1e-2 * vscale_c)
        okk = bool(((kcache - kref).abs() <= tolk).all())
        okv = bool(((vcache - vref).abs() <= tolv).all())
        exact = ((kcache == kref).float().mean().item(), (vcache == vref).float().mean().item())
        check(f"cache {tag}", okk and okv and torch.isfinite(kcache).all().item() and torch.isfinite(vcache).all().item(),
              exact_fraction=tuple(round(x, 4) for x in exact))
        # untouched slots stay zero
        mask = torch.ones(nblk * PAGE, dtype=torch.bool, device="cuda")
        mask[slots] = False
        check(f"other slots {tag}", bool((kc.view(-1, 192)[mask].float() == 0).all()))
print(f"{fails} failed")
sys.exit(1 if fails else 0)
