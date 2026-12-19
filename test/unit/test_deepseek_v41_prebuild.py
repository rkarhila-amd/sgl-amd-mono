"""DeepSeek-V4.1's prebuild jobs (runner.launch_jobs, common/prebuild.py) on CPU: a job
names the build its runner launcher was made from, and a prebuild worker's code path
builds each launch kind without a GPU."""

import pytest

pytest.importorskip("flydsl")

from sgl_amd_mono.common import prebuild as pb  # noqa: E402
from sgl_amd_mono.deepseek_v41.gfx950 import layer  # noqa: E402
from sgl_amd_mono.deepseek_v41.gfx950.runner import DSV41MonoRunner  # noqa: E402


@pytest.fixture(autouse=True)
def _no_gpu(monkeypatch):
    # the capture check asks the device, which a CPU test has none of
    monkeypatch.setattr(
        "sgl_amd_mono.deepseek_v41.gfx950.runner.no_capture", lambda what: None
    )


def _runner(tp=4, **route):
    """A runner without its device buffers: what the launch keys read."""
    r = DSV41MonoRunner.__new__(DSV41MonoRunner)
    r.tp, r.rank = tp, 0
    from sgl_amd_mono.deepseek_v41.gfx950 import runner

    r.route = (
        dict(experts=runner.EXPERTS, topk=runner.ROUTE_TOPK, swa_width=runner.WINDOW)
        | route
    )
    r.ug_groups = None
    r.timeline_on = False
    r.token_par_on = True
    r.shuffled = False
    r.fault_site = r.fault_after = 0
    r._kernels = {}
    r.k2i = None
    return r


def test_a_job_names_the_build_of_its_launcher(monkeypatch):
    built = {}
    for name in ("build_mono_k1", "build_mono_k2", "build_mono_ffn"):

        def fake(key, _name=name):
            launch = object()
            built[id(launch)] = (_name, key)
            return launch

        monkeypatch.setattr("sgl_amd_mono.deepseek_v41.gfx950.runner." + name, fake)
    r = _runner()
    jobs = r.launch_jobs(
        3, k1={(True, False, False), (False, True, True)}, k2={(True, False)}, ffn=True
    )
    assert len(jobs) == 4
    for builder, kw, launch in jobs:
        name, key = built[id(launch)]
        assert builder.endswith(":" + name)
        assert kw == {"key": key}


def test_the_drafts_two_field_k1_variants():
    r = _runner()
    jobs = r.launch_jobs(2, k1={(False, False), (True, False)}, k2={(False, False)})
    assert [kw["key"].fold for _, kw, _ in jobs[:2]] == [False, True]
    assert not any(kw["key"].iq for _, kw, _ in jobs)


@pytest.mark.parametrize("kind", ["build_mono_k1", "build_mono_k2", "build_mono_ffn"])
def test_a_worker_builds_each_launch_kind(kind, tmp_path, monkeypatch):
    monkeypatch.setenv("FLYDSL_GPU_ARCH", "gfx950")
    builder = "sgl_amd_mono.deepseek_v41.gfx950.layer:" + kind
    kw = {"key": layer.MonoBuild(2, 4, kt=kind != "build_mono_ffn")}
    job = dict(name=pb.job_name(builder, kw), builder=builder, kwargs=kw)
    r = pb._build_one(job, str(tmp_path))
    assert r.get("path") or r.get("warmed"), r


def test_a_worker_builds_k2i(tmp_path, monkeypatch):
    monkeypatch.setenv("FLYDSL_GPU_ARCH", "gfx950")
    from sgl_amd_mono.deepseek_v41.gfx950 import runner

    job = dict(
        name=pb.job_name(runner._K2I, {"tokens": 2}),
        builder=runner._K2I,
        kwargs={"tokens": 2},
    )
    r = pb._build_one(job, str(tmp_path))
    assert r.get("path") or r.get("warmed"), r
