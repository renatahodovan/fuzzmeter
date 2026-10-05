#!/usr/bin/env bash
set -euo pipefail

: "${OUT:?OUT must be set}"
: "${TARGET_NAME:?TARGET_NAME must be set}"

cd /src/quickjs

# Makefile should not override externally provided compiler flags.
sed -i -e 's/CFLAGS=/CFLAGS+=/' Makefile
sed -i -e 's/#define USE_WORKER/\/\/#define USE_WORKER/' quickjs-libc.c
sed -i -e 's/JS_SetModuleLoaderFunc(rt, NULL, js_module_loader, NULL);/JS_SetModuleLoaderFunc2(rt, NULL, js_module_loader, js_module_check_attributes, NULL);/' fuzz/fuzz_common.c
# The Makefile compiles with clang and adds libFuzzer's instrumentation to the fuzz objects; they
# have to take the compiler and the instrumentation of the build (CC, CFLAGS) instead.
sed -i -e 's/ -fsanitize=fuzzer-no-link//' Makefile
CONFIG_CLANG=y make CC="$CC" libquickjs.fuzz.a .obj/fuzz_common.o .obj/libregexp.fuzz.o .obj/cutils.fuzz.o .obj/libunicode.fuzz.o

zip -r "${OUT}/fuzz_eval_seed_corpus.zip" /src/quickjs-corpus/js/*.js
zip -r "${OUT}/fuzz_compile_seed_corpus.zip" /src/quickjs-corpus/js/*.js

# libfuzzer_grammarinator wraps the fuzz target entry point through its integration
# header and links two libraries as the fuzzing engine.
EXTRA_FLAGS=""
if [ "${FUZZER:-}" = "libfuzzer_grammarinator" ]; then
    EXTRA_FLAGS="${LIBFUZZER_FLAGS}"
fi

build_fuzz_target() {
    local target="$1"
    shift
    $CC $CFLAGS -I. -c "fuzz/${target}.c" $EXTRA_FLAGS -o "${target}.o"
    $CXX $CXXFLAGS "${target}.o" -o "${OUT}/${target}" "$@" $LIB_FUZZING_ENGINE
}

case "${TARGET_NAME}" in
    fuzz_eval)
        build_fuzz_target fuzz_eval .obj/fuzz_common.o libquickjs.fuzz.a
        ;;
    fuzz_compile)
        build_fuzz_target fuzz_compile .obj/fuzz_common.o libquickjs.fuzz.a
        ;;
    fuzz_regexp)
        build_fuzz_target fuzz_regexp .obj/libregexp.fuzz.o .obj/cutils.fuzz.o .obj/libunicode.fuzz.o
        ;;
    *)
        printf 'Unsupported QuickJS fuzz target: %s\n' "${TARGET_NAME}" >&2
        exit 1
        ;;
esac
