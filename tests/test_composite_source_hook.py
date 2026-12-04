# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for composite source hook helpers.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path

from fuzzmeter.composite.source_hook import redact_source_info, run_source_hook, source_hook_context
from fuzzmeter.config import Benchmark, CampaignCase
from fuzzmeter.config.models import Fuzzer, FuzzTarget


class CompositeSourceHookTest(unittest.TestCase):
    '''Verify source hook redaction and missing-hook behavior.'''

    def test_redacts_common_secret_keys_and_private_paths(self) -> None:
        '''Sensitive source hook values are not persisted verbatim.'''
        redacted = redact_source_info(
            {
                'api_key': 'abc',
                'nested': {'password': 'pw'},
                'path': '/Users/alice/project/src',
                'windows_path': r'C:\Users\bob\project\src',
            }
        )

        self.assertEqual('<redacted>', redacted['api_key'])
        self.assertEqual('<redacted>', redacted['nested']['password'])
        self.assertEqual('<private>/project/src', redacted['path'])
        self.assertEqual(r'<private>\project\src', redacted['windows_path'])

    def test_missing_hook_returns_missing_status(self) -> None:
        '''Absent source hooks are represented explicitly.'''
        result = run_source_hook(Path('/no/such/source-info.py'), {}, 'benchmark_source')

        self.assertEqual('missing', result.status)
        self.assertIsNone(result.data)

    def test_context_uses_redacted_configs(self) -> None:
        '''Hook context exposes safe campaign case metadata.'''
        ctx = source_hook_context(
            CampaignCase(
                fuzzer=Fuzzer(id='libfuzzer', name='libfuzzer', src_dir=Path('/fuzzers/libfuzzer')),
                fuzz_target=FuzzTarget(
                    benchmark=Benchmark(name='zlib', src_dir=Path('/benchmarks/zlib'), config_path=Path('/benchmarks/zlib/benchmark.yaml')),
                    fuzz_target='compress',
                    input_mode='file',
                ),
                build_config={'token': 'secret', 'safe': 'ok'},
            )
        )

        self.assertEqual('libfuzzer', ctx['fuzzer_id'])
        self.assertEqual('libfuzzer', ctx['fuzzer_name'])
        self.assertEqual('zlib', ctx['benchmark'])
        self.assertEqual('<redacted>', ctx['build_config']['token'])
        self.assertEqual('ok', ctx['build_config']['safe'])

    def test_error_stderr_redacts_private_paths(self) -> None:
        '''Hook error text is sanitized before it is stored in metadata.'''
        with tempfile.TemporaryDirectory() as tmp:
            hook = Path(tmp) / 'source-info.py'
            hook.write_text(
                'import sys\nsys.stderr.write("/Users/alice/project/source_info.py failed")\nsys.exit(2)\n',
                encoding='utf-8',
            )

            result = run_source_hook(hook, {}, 'benchmark_source')

        self.assertEqual('error', result.status)
        self.assertEqual('<private>/project/source_info.py failed', result.error)

    def test_builtin_source_hooks_report_declared_revisions(self) -> None:
        '''Every built-in benchmark and fuzzer hook returns an identifier.'''
        root = Path(__file__).resolve().parents[1]
        for category in ('benchmarks', 'fuzzers'):
            for directory in sorted((root / category).iterdir()):
                if not directory.is_dir():
                    continue
                if category == 'benchmarks' and not (directory / 'Dockerfile').is_file():
                    continue
                if category == 'fuzzers' and directory.name.startswith('__'):
                    continue
                with self.subTest(category=category, name=directory.name):
                    self.assertTrue((directory / 'source_info.py').is_file())
                    scope = 'benchmark_source' if category == 'benchmarks' else 'fuzzer_version'
                    result = run_source_hook(directory / 'source_info.py', {}, scope)
                    self.assertEqual('ok', result.status, result.error)
                    self.assertRegex(result.data['fuzzmeter_revision'], r'^[0-9a-f]{40}$')

        lua = run_source_hook(root / 'benchmarks/lua/source_info.py', {}, 'benchmark_source')
        self.assertEqual('b35736b9d71182bae67492af2a387b3f6e89fd05', lua.data['sources']['lua']['lua'])
        sqlite = run_source_hook(root / 'benchmarks/sqlite3/source_info.py', {}, 'benchmark_source')
        self.assertEqual(64, len(sqlite.data['sources']['sqlite3']['sqlite3']))

    def test_fuzzer_source_hook_includes_parent_and_source_dependencies(self) -> None:
        '''The identifier includes revisions from every image source in the fuzzer closure.'''
        root = Path(__file__).resolve().parents[1]
        aflplusplus = Fuzzer(id='aflplusplus', name='aflplusplus', src_dir=root / 'fuzzers/aflplusplus')
        grammarinator = Fuzzer(id='grammarinator', name='grammarinator', src_dir=root / 'fuzzers/grammarinator')
        fuzzer = Fuzzer(
            id='afl_grammarinator', name='afl_grammarinator', src_dir=root / 'fuzzers/afl_grammarinator',
            parent=aflplusplus, source_dependencies=[grammarinator],
        )
        case = CampaignCase(
            fuzzer=fuzzer,
            fuzz_target=FuzzTarget(
                benchmark=Benchmark(name='lua', src_dir=root / 'benchmarks/lua',
                                    config_path=root / 'benchmarks/lua/benchmark.yaml'),
                fuzz_target='fuzz_lua', input_mode='file',
            ),
        )

        context = source_hook_context(case)
        result = run_source_hook(fuzzer.src_dir / 'source_info.py', context, 'fuzzer_version')

        self.assertEqual('ok', result.status, result.error)
        self.assertEqual('v4.35c', result.data['sources']['aflplusplus']['aflplusplus'])
        self.assertEqual('a6a75d576d97fb1462b84e4469f3fbeb439184a7',
                         result.data['sources']['grammarinator']['grammarinator'])
        self.assertEqual('a6a75d576d97fb1462b84e4469f3fbeb439184a7',
                         result.data['sources']['afl_grammarinator']['grammarinator'])


if __name__ == '__main__':
    unittest.main()
