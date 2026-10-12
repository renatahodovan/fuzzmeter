# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Unit tests for the AFL++ fuzzer adapter.'''

from __future__ import annotations

import unittest

from unittest.mock import patch

from fuzzers.aflplusplus.run import fuzz as aflplusplus_fuzzer


class AflplusplusFuzzerTest(unittest.TestCase):
    '''Verify the command line that the AFL++ adapter builds.'''

    def test_cmplog_build_is_found_in_the_runner_image(self) -> None:
        # The trials run a copy of the target binary, away from the build output of the image.
        with patch('os.path.exists', side_effect=lambda path: path == '/out/cmplog/target'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'prepare_fuzz_environment'), \
             patch.object(aflplusplus_fuzzer.afl_fuzzer, 'run_afl_fuzz') as run_afl_fuzz, \
             patch.dict('os.environ', {'FM_FUZZER_RUNTIME_CONFIG_JSON': '{}'}, clear=True):
            aflplusplus_fuzzer.fuzz('in', 'out', '/run/built_bins/target', 'in_process')

        flags = run_afl_fuzz.call_args.kwargs['additional_flags']
        self.assertEqual('/out/cmplog/target', flags[flags.index('-c') + 1])


if __name__ == '__main__':
    unittest.main()
