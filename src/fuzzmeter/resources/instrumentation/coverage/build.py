# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

"""Build the target binary that replays snapshots for coverage and crashes alike."""

from __future__ import annotations

import json
import os
import subprocess
import tempfile

from pathlib import Path

from fuzzmeter.resources.instrumentation import utils

COVERAGE_BUILD_METADATA_PATH = Path('/opt/fuzzmeter/meta/coverage-build.json')
LIBFUZZER_PATH = Path('/opt/fuzzmeter/tools/lib/libFuzzer.a')
PROFILE_HOOK_SOURCE = Path(__file__).with_name('profile_hook.c')
COVERAGE_CFLAGS = [
    '-fprofile-instr-generate',
    '-fprofile-update=atomic',
    '-fcoverage-mapping',
]
SANITIZER_CFLAGS = [
    '-fsanitize=address',
    '-fsanitize=array-bounds,bool,builtin,enum,float-divide-by-zero,function,'
    'integer-divide-by-zero,null,object-size,return,returns-nonnull-attribute,'
    'shift,signed-integer-overflow,unreachable,vla-bound,vptr',
    '-fno-sanitize-recover=array-bounds,bool,builtin,enum,float-divide-by-zero,'
    'function,integer-divide-by-zero,null,object-size,return,'
    'returns-nonnull-attribute,shift,signed-integer-overflow,unreachable,'
    'vla-bound,vptr',
]


def build():
    """Build the sanitized coverage binary and record the compiler settings requested."""
    cflags = ['-O1', '-g', '-fno-omit-frame-pointer', '-fno-optimize-sibling-calls', *SANITIZER_CFLAGS, *COVERAGE_CFLAGS]

    # Since clang 17, -fsanitize=function checks C code too, where calling a callback through a
    # pointer whose parameter is void * instead of the concrete type is a common and harmless idiom
    # (e.g., the allocator of QuickJS). The check then aborts the reproduction of every input at
    # that call, before the crash it reproduces, and every crash gets the same bug key.
    utils.append_flags('CFLAGS', [*cflags, '-fno-sanitize=function'])
    utils.append_flags('CXXFLAGS', cflags)
    utils.append_flags('LDFLAGS', ['-fsanitize=address'])

    os.environ['CC'] = '/usr/bin/clang-18'
    os.environ['CXX'] = '/usr/bin/clang++-18'
    os.environ['FUZZER_LIB'] = str(LIBFUZZER_PATH)
    utils.apply_configured_env(utils.get_build_env())
    link_profile_hook_into_libfuzzer()

    COVERAGE_BUILD_METADATA_PATH.parent.mkdir(parents=True, exist_ok=True)
    COVERAGE_BUILD_METADATA_PATH.write_text(
        json.dumps(
            {
                'schema_version': 1,
                'type': 'fuzzmeter.coverage.build',
                'requested_cflags': os.environ.get('CFLAGS', ''),
                'requested_cxxflags': os.environ.get('CXXFLAGS', ''),
                'clang_version': subprocess.check_output(
                    [os.environ['CC'], '--version'],
                    text=True,
                ).strip(),
            },
            indent=2,
            sort_keys=True,
        ),
        encoding='utf-8',
    )
    utils.build_benchmark()


def link_profile_hook_into_libfuzzer() -> None:
    """Make the libFuzzer of this build write the coverage of the runs that a sanitizer ends.

    The hook overrides a weak symbol of the sanitizer runtime, which the linker only replaces with
    an object that it links anyway, not with an archive member that nothing else needs. So the hook
    becomes a part of libFuzzer's main, which every in-process target links, and the archive stays
    at its path, which benchmark builds may test. Only this build container sees the change.
    """
    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp = Path(tmp_dir)
        subprocess.check_call([os.environ['CC'], '-c', '-O2', '-fPIC', str(PROFILE_HOOK_SOURCE), '-o', 'hook.o'], cwd=tmp)
        subprocess.check_call(['ar', 'x', str(LIBFUZZER_PATH), 'FuzzerMain.o'], cwd=tmp)
        subprocess.check_call(['ld', '-r', '-o', 'main.o', 'FuzzerMain.o', 'hook.o'], cwd=tmp)
        (tmp / 'main.o').replace(tmp / 'FuzzerMain.o')
        subprocess.check_call(['ar', 'r', str(LIBFUZZER_PATH), 'FuzzerMain.o'], cwd=tmp)
