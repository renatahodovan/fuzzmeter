// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

// Takes the whole input as one regular expression, unlike the fuzz target of PCRE2,
// which derives its options and the subject from the input, so that grammar fuzzers can
// produce the inputs. The pattern is compiled without and with UTF and Unicode
// properties, and matched against fixed subjects and against itself, first by the
// interpreter, then by the JIT compiler.

#include <stddef.h>
#include <stdint.h>
#include <string.h>

#define PCRE2_CODE_UNIT_WIDTH 8
#include "pcre2.h"

static const char *const subjects[] = {
    "",
    "abc",
    "The quick brown fox jumps over the lazy dog.\nPack my box with five dozen liquor jugs!",
    "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaab",
    "0123456789 \t\r\n!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~",
    "foo@example.com http://example.com/a?b=c#d 2026-10-05 12:34:56",
    "\xc3\xa1rv\xc3\xadzt\xc5\xb1r\xc5\x91 t\xc3\xbck\xc3\xb6rf\xc3\xbar\xc3\xb3g\xc3\xa9p \xe2\x82\xac \xf0\x9f\x98\x80",
};

static void match_all(const pcre2_code *code, pcre2_match_data *match_data, pcre2_match_context *match_context,
                      const uint8_t *pattern, size_t pattern_size) {
    for (size_t i = 0; i < sizeof(subjects) / sizeof(subjects[0]); ++i) {
        pcre2_match(code, (PCRE2_SPTR)subjects[i], strlen(subjects[i]), 0, 0, match_data, match_context);
    }
    pcre2_match(code, (PCRE2_SPTR)pattern, pattern_size, 0, 0, match_data, match_context);
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    static const uint32_t compile_options[] = {0, PCRE2_UTF | PCRE2_UCP};

    pcre2_match_context *match_context = pcre2_match_context_create(NULL);
    pcre2_set_match_limit(match_context, 10000);
    pcre2_set_depth_limit(match_context, 1000);
    pcre2_set_heap_limit(match_context, 10000);

    for (size_t i = 0; i < sizeof(compile_options) / sizeof(compile_options[0]); ++i) {
        int error_code;
        PCRE2_SIZE error_offset;
        pcre2_code *code = pcre2_compile((PCRE2_SPTR)data, size, compile_options[i], &error_code, &error_offset, NULL);
        if (code == NULL) {
            continue;
        }
        pcre2_match_data *match_data = pcre2_match_data_create_from_pattern(code, NULL);
        match_all(code, match_data, match_context, data, size);
        if (pcre2_jit_compile(code, PCRE2_JIT_COMPLETE) == 0) {
            match_all(code, match_data, match_context, data, size);
        }
        pcre2_match_data_free(match_data);
        pcre2_code_free(code);
    }

    pcre2_match_context_free(match_context);
    return 0;
}
