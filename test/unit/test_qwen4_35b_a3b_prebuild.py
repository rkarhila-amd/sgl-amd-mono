"""Qwen4-35B-A3B's prebuild path (runner.prebuild / kernel, common/prebuild.py) on
CPU: the first batch size hands every batch size's launches to the workers, each new
launcher takes its object, and the pool goes once they all have. Real FlyDSL
builds, but a small launch (Kimi-K3's K1 front) stands in for the 11 large ones."""

import pytest

pytest.importorskip("flydsl")

from sgl_amd_mono.common import prebuild as pb  # noqa: E402
from sgl_amd_mono.qwen4_35b_a3b.gfx950 import runner as R  # noqa: E402

SMALL = "sgl_amd_mono.kimi_k3.gfx950.attention.kda:build"


def _key(nblocks):
    from sgl_amd_mono.kimi_k3.gfx950.attention.kda import KdaPreBuild

    return KdaPreBuild(tokens=6, qlen=6, nblocks=nblocks, delta=False, state_len=8, ring=True)  # fmt: skip


@pytest.fixture
def runner(monkeypatch):
    import flydsl.compiler as flyc

    from sgl_amd_mono.kimi_k3.gfx950.attention import kda

    monkeypatch.setattr(R, "no_capture", lambda what: None)
    monkeypatch.setattr(R, "_BUILDER", SMALL)
    monkeypatch.setattr(
        "sgl_amd_mono.qwen4_35b_a3b.gfx950.kernel.build_qwen4_35b_a3b_kernel", kda.build
    )
    # loading needs a GPU; which object a launcher took is what these tests follow
    if hasattr(flyc, "load_module"):  # FlyDSL 0.5.0 has none: its disk cache instead
        monkeypatch.setattr(flyc, "load_module", lambda path: ("loaded", path))
    monkeypatch.setattr(pb, "_SHARED", None)
    r = R.VerifyRunner.__new__(R.VerifyRunner)
    r._kernels, r._prebuilt, r._attached = {}, {}, set()
    yield r
    pb.close_shared_pool()


def test_each_launcher_takes_its_object_and_the_pool_goes(runner):
    first, rest = [_key(2)], [_key(3)]
    runner.prebuild(first, rest)
    assert len(runner._prebuilt) == 2 and pb._SHARED is not None
    for key in first + rest:
        launch = runner.kernel(key)
        if pb.aot_supported():
            assert launch._cf[0] == "loaded"
        assert runner.kernel(key) is launch
    assert runner._attached == {first[0], rest[0]}
    assert pb._SHARED is None  # every prebuilt launch has its object: workers gone


def test_prebuilding_off_compiles_at_the_first_call(runner, monkeypatch):
    # (the builder keeps its launchers: each test its own keys)
    monkeypatch.setenv(pb.ENV, "0")
    runner.prebuild([_key(5)], [])
    assert runner._prebuilt == {} and pb._SHARED is None
    assert getattr(runner.kernel(_key(5)), "_cf", None) is None


def test_a_key_not_predicted_compiles_at_its_first_call(runner):
    runner.prebuild([_key(6)], [])
    launch = runner.kernel(_key(4))
    assert getattr(launch, "_cf", None) is None
    assert pb._SHARED is not None  # the predicted one is still to come
