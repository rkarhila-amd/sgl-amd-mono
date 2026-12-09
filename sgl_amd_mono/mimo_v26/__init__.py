"""MiMo-V2.6-Pro decode on MI355X: SGLang general-plugin features (opt-in flags), plus the AITER patches and tools
used to develop them (see README.md). register() is a `sglang.srt.plugins` entry point; SGLang runs it in every
process. Each feature is off unless its flag is set and checks the SGLang internals it touches first; a changed
internal logs an error and leaves that path stock.
"""

import logging
import os

logger = logging.getLogger("sgl_amd_mono.mimo_v26")
_registered = []


def register() -> None:
    if os.environ.get("SGL_MIMO", "1") == "0" or _registered:
        return
    _registered.append(os.getpid())
    from . import hooks

    installed = hooks.register_all()
    if installed:
        logger.info("mimo_v26: plugin features installed (pid %d): %s", os.getpid(), ", ".join(installed))
