# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for instrumentation utility context managers.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzmeter.resources.instrumentation.coverage import build as coverage_build
from fuzzmeter.resources.instrumentation.utils import get_dictionary_path, report_exit, restore_directory


class InstrumentationUtilsTest(unittest.TestCase):
    '''Verify instrumentation utility cleanup behavior.'''

    def test_report_exit_prints_the_code_and_the_output_of_a_failure(self) -> None:
        with patch('builtins.print') as printed:
            report_exit(['/out/fuzzer', '-i'], 0, stdout='fine')
            report_exit(['/out/fuzzer', '-i'], -9, stdout=b'last line', stderr='')

        lines = [call.args[0] for call in printed.call_args_list]
        self.assertEqual(lines[0], '[fuzzmeter] fuzzer exited with code 0')
        self.assertEqual(lines[1], '[fuzzmeter] fuzzer exited with code -9')
        self.assertEqual(lines[2], '[fuzzmeter] stdout of fuzzer:\nlast line')
        self.assertEqual(len(lines), 3)

    def test_restore_directory_restores_after_wrapped_exception(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            directory = Path(tmp_dir) / 'work'
            directory.mkdir()
            (directory / 'original').write_text('original', encoding='utf-8')

            with (
                self.assertRaisesRegex(RuntimeError, 'wrapped failure'),
                restore_directory(directory),
            ):
                (directory / 'original').unlink()
                (directory / 'changed').write_text('changed', encoding='utf-8')
                raise RuntimeError('wrapped failure')

            self.assertEqual(['original'], [path.name for path in directory.iterdir()])
            self.assertEqual('original', (directory / 'original').read_text(encoding='utf-8'))

    def test_dictionary_path_is_the_one_the_campaign_passes(self) -> None:
        '''Fuzzers get a dictionary only through FM_DICTIONARY, never by looking next to the target.'''
        with patch.dict('os.environ', {'FM_DICTIONARY': '/run/trial/dictionary.dict'}):
            self.assertEqual('/run/trial/dictionary.dict', get_dictionary_path())
        with patch.dict('os.environ', clear=True):
            self.assertIsNone(get_dictionary_path())


class CoverageBuildTest(unittest.TestCase):
    '''Verify the sanitizer flags of the replay build.'''

    def test_function_type_check_is_left_out_of_c_only(self) -> None:
        with (
            tempfile.TemporaryDirectory() as tmp_dir,
            patch.dict('os.environ', {'CFLAGS': '', 'CXXFLAGS': '', 'LDFLAGS': ''}),
            patch.object(coverage_build, 'COVERAGE_BUILD_METADATA_PATH', Path(tmp_dir) / 'coverage-build.json'),
            patch.object(coverage_build.subprocess, 'check_output', return_value='clang version 18.1.3\n'),
            patch.object(coverage_build, 'link_profile_hook_into_libfuzzer'),
            patch.object(coverage_build.utils, 'build_benchmark'),
            patch.object(coverage_build.utils, 'get_build_env', return_value={}),
        ):
            coverage_build.build()
            cflags = coverage_build.os.environ['CFLAGS'].split()
            cxxflags = coverage_build.os.environ['CXXFLAGS'].split()

        self.assertEqual('-fno-sanitize=function', cflags[-1])
        self.assertNotIn('-fno-sanitize=function', cxxflags)
        self.assertIn('function', [check for flag in cxxflags if flag.startswith('-fsanitize=') for check in flag.split('=', 1)[1].split(',')])


if __name__ == '__main__':
    unittest.main()
