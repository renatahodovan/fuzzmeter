#!/usr/bin/env bash
set -euo pipefail

: "${OUT:?OUT must be set}"

cd /src/pcre2

./autogen.sh
./configure --disable-shared --enable-jit
make -j"$(nproc)" libpcre2-8.la

# libfuzzer_grammarinator wraps the fuzz target entry point through its integration
# header and links two libraries as the fuzzing engine.
EXTRA_FLAGS=""
if [ "${FUZZER:-}" = "libfuzzer_grammarinator" ]; then
    EXTRA_FLAGS="${LIBFUZZER_FLAGS}"
fi
$CC $CFLAGS -Isrc -c /src/pattern.c $EXTRA_FLAGS -o pattern.o
$CXX $CXXFLAGS pattern.o -o "${OUT}/pattern" .libs/libpcre2-8.a $LIB_FUZZING_ENGINE

# The single-line patterns of the Perl-compatible and the PCRE2-specific tests are the
# seeds.
mkdir -p seeds
python3 - <<'PY'
import re
from pathlib import Path

patterns = {}
for name in ('testinput1', 'testinput2'):
    for line in Path('testdata', name).read_bytes().splitlines():
        match = re.fullmatch(rb'/(.+)/[A-Za-z0-9_,=-]*', line)
        if match:
            patterns.setdefault(match.group(1), len(patterns))
for pattern, index in patterns.items():
    Path('seeds', f'{index:05d}').write_bytes(pattern)
PY
zip -j -q "${OUT}/pattern_seed_corpus.zip" seeds/*
