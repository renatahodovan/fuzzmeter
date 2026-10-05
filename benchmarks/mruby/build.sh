#!/usr/bin/env bash
set -euo pipefail

: "${OUT:?OUT must be set}"

cd /src/mruby

export LD="${CC}"
export LDFLAGS="${CFLAGS}"
rake -j"$(nproc)" all

# The fuzz target of mruby declares its input non-const, which the libFuzzer integration
# of Grammarinator does not accept.
sed -e 's/LLVMFuzzerTestOneInput(uint8_t \*Data/LLVMFuzzerTestOneInput(const uint8_t *Data/' \
    oss-fuzz/mruby_fuzzer.c > mruby_fuzzer.c

# libfuzzer_grammarinator wraps the fuzz target entry point through its integration
# header and links two libraries as the fuzzing engine.
EXTRA_FLAGS=""
if [ "${FUZZER:-}" = "libfuzzer_grammarinator" ]; then
    EXTRA_FLAGS="${LIBFUZZER_FLAGS}"
fi
$CC $CFLAGS -Iinclude -Ibuild/host/include -c mruby_fuzzer.c $EXTRA_FLAGS -o mruby_fuzzer.o
$CXX $CXXFLAGS mruby_fuzzer.o -o "${OUT}/mruby_fuzzer" build/host/lib/libmruby.a -lm $LIB_FUZZING_ENGINE

zip -j -q "${OUT}/mruby_fuzzer_seed_corpus.zip" /src/mruby_seeds/*
