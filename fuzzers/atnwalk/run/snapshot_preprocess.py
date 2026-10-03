#!/usr/bin/env python3
# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Decode ATNwalk snapshot corpora through the shared Grammarinator preprocessor.'''

from __future__ import annotations

from grammarinator.run import snapshot_preprocess as grammarinator_preprocess

# The ATNwalk decoder turns one encoded input of its standard input into the raw input.
DECODE_LOOP = 'out=$1; shift; for f; do /out/atnwalk-decode < "$f" > "$out/${f##*/}" || exit 1; done'

if __name__ == '__main__':
    grammarinator_preprocess.main(lambda out_dir, input_paths: ['sh', '-c', DECODE_LOOP, 'sh', out_dir, *input_paths])
