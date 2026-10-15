# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Read the declared Docker source revisions for composite source hooks.'''

from __future__ import annotations

import json
import re
import subprocess
import sys

from pathlib import Path
from typing import Any


_SOURCE_REVISION = re.compile(r'^ENV FM_SOURCE_([A-Z0-9_]+)_REV=(\S+)$', re.MULTILINE)


def _source_identifier(source_dir: Path, context: dict[str, Any]) -> dict[str, Any]:
    '''Identify local integration code and the sources declared by its Dockerfiles.'''
    source_dir = source_dir.resolve()
    root = source_dir.parents[1]
    revision = subprocess.run(
        ['git', '-C', str(root), 'rev-parse', 'HEAD'],
        check=True,
        capture_output=True,
        text=True,
        timeout=2,
    ).stdout.strip()

    is_fuzzer = source_dir.parent.name == 'fuzzers'
    names = context.get('fuzzer_sources', [source_dir.name]) if is_fuzzer else [source_dir.name]
    sources: dict[str, dict[str, str]] = {}
    for name in dict.fromkeys(names):
        directory = source_dir.parent / name
        dockerfile = directory / 'build' / 'Dockerfile' if is_fuzzer else directory / 'Dockerfile'
        if dockerfile.is_file():
            refs = {
                source.lower(): value
                for source, value in _SOURCE_REVISION.findall(dockerfile.read_text(encoding='utf-8'))
            }
            if refs:
                sources[name] = refs

    return {'fuzzmeter_revision': revision, 'sources': sources}


def main(script_path: str) -> None:
    '''Write the source identifier expected by the composite hook runner.'''
    print(json.dumps(_source_identifier(Path(script_path).parent, json.load(sys.stdin)), sort_keys=True))
