"""Qwen3.8-A95B's launches built by a prebuild worker's code path (common/prebuild.py,
``_build_one``) on CPU: each launch kind's builder runs without a GPU, its launcher
takes only runtime Int32 / Int64 arguments, and the build gives an object (or, on
FlyDSL without ``load_module``, a disk-cache entry)."""

import pytest

pytest.importorskip("flydsl")

from sgl_amd_mono.common import prebuild as pb  # noqa: E402
from sgl_amd_mono.qwen38_a95b_mxfp4 import spec  # noqa: E402
from sgl_amd_mono.qwen38_a95b_mxfp4.gfx950 import gdn  # noqa: E402
from sgl_amd_mono.qwen38_a95b_mxfp4.gfx950 import layer as k2  # noqa: E402
from sgl_amd_mono.qwen38_a95b_mxfp4.gfx950.mono import blocks  # noqa: E402

CASES = [
    (spec._GDN_BUILD, gdn.K1Build(tokens=1, qq=True)),
    (spec._K2_BUILD, k2.K2Build(tokens=2, fse=True, oq=True)),
    (spec._LAYER_BUILD, blocks.LayerBuild(tokens=16)),
]


@pytest.mark.parametrize("builder,key", CASES, ids=["k1", "k2", "layer"])
def test_a_worker_builds_each_launch_kind(builder, key, tmp_path, monkeypatch):
    # a worker's environment (Pool.worker_env): the target given, no GPU
    monkeypatch.setenv("FLYDSL_GPU_ARCH", "gfx950")
    job = dict(
        name=pb.job_name(builder, {"key": key}), builder=builder, kwargs={"key": key}
    )
    r = pb._build_one(job, str(tmp_path))
    assert r.get("path") or r.get("warmed"), r


def test_the_builders_by_name_are_the_ones_the_spec_compiles():
    assert pb._resolve(spec._GDN_BUILD, {"key": CASES[0][1]}) is gdn.build(CASES[0][1])
    assert pb._resolve(spec._K2_BUILD, {"key": CASES[1][1]}) is k2.build(CASES[1][1])
    assert pb._resolve(spec._LAYER_BUILD, {"key": CASES[2][1]}) is blocks.build_layer(
        CASES[2][1]
    )
