# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

"""Define normalized paths exposed by fuzzer adapters."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class OutputPaths:
    # A fuzzer that runs as several instances keeps one root of each kind per instance.
    corpus_roots: tuple[Path, ...]
    crashes_roots: tuple[Path, ...]
    hangs_roots: tuple[Path, ...] = ()
    # Names of files in crashes_roots that are not crashes, e.g., the timeouts that a fuzzer keeps there.
    non_crash_prefixes: tuple[str, ...] = ()
