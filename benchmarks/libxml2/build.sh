#!/usr/bin/env bash
set -euo pipefail

export SANITIZER="${SANITIZER:-address}"
export ARCHITECTURE="${ARCHITECTURE:-$(uname -m)}"

cd /src/libxml2

case "${TARGET_NAME:-reader}" in
    xml_plain)
        ./autogen.sh \
            --disable-shared \
            --without-debug \
            --without-http \
            --without-python \
            --with-zlib
        make -j"$(nproc)" libxml2.la

        # libfuzzer_grammarinator wraps the fuzz target entry point through its
        # integration header and links two libraries as the fuzzing engine.
        EXTRA_FLAGS=""
        if [ "${FUZZER:-}" = "libfuzzer_grammarinator" ]; then
            EXTRA_FLAGS="${LIBFUZZER_FLAGS}"
        fi
        $CC $CFLAGS -Wno-deprecated-declarations -Iinclude -c /src/xml_plain.c $EXTRA_FLAGS -o xml_plain.o
        $CXX $CXXFLAGS xml_plain.o -o "${OUT}/xml_plain" \
            .libs/libxml2.a -Wl,-Bstatic -lz -Wl,-Bdynamic $LIB_FUZZING_ENGINE

        # The XML documents of the test suite are the seeds: the documents of its top directory,
        # with the ones of the directories that test validation, XInclude, schemas and
        # canonicalization, named after their directories.
        seeds="$(mktemp -d)"
        {
            find test -maxdepth 1 -type f -size -64k
            find test/valid -maxdepth 1 -name '*.xml' -size -64k
            find test/XInclude/docs -maxdepth 1 -type f -size -64k
            find test/schemas -maxdepth 1 -name '*.xsd' -size -64k
            find test/relaxng -maxdepth 1 -name '*.rng' -size -64k
            find test/c14n/without-comments test/c14n/with-comments test/c14n/exc-without-comments \
                -maxdepth 1 -name '*.xml' -size -64k
        } | while read -r path; do
            cp "${path}" "${seeds}/$(printf '%s' "${path#test/}" | sed 's|/|__|g')"
        done
        zip -j -q "${OUT}/xml_plain_seed_corpus.zip" "${seeds}"/*
        rm -rf "${seeds}"
        ;;
    *)
        ./fuzz/oss-fuzz-build.sh
        ;;
esac
