# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Characterization tests for the coverage replay worker.'''

from __future__ import annotations

import json
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzmeter.reporting.keys import COV_METRICS
from fuzzmeter.repro import coverage_measure
from fuzzmeter.resources.instrumentation.coverage import build as coverage_build
from tests.support.entrypoints import load_entrypoint

coverage_sets = load_entrypoint('coverage_sets')
coverage_worker = load_entrypoint('coverage_worker')


def _function_export(
    *,
    name: str = '_Z6chooseIiEvT_',
    true_count: object = 1,
    false_count: object = 0,
) -> dict:
    '''Build a minimal Clang 18 per-function coverage export.'''

    return {
        'data': [
            {
                'files': [],
                'functions': [
                    {
                        'name': name,
                        'filenames': ['/src/template.cc'],
                        'count': 1,
                        'regions': [[10, 1, 12, 2, 1, 0, 0, 0]],
                        'branches': [[11, 3, 11, 12, true_count, false_count, 0, 0, 0]],
                    }
                ],
            }
        ]
    }


class CoverageWorkerTest(unittest.TestCase):
    '''Verify coverage worker batch execution behavior.'''

    def test_coverage_metrics_match_reporting_keys(self) -> None:
        '''Verify the container copy of the metric names has not drifted.'''
        # The container entrypoint cannot import reporting.keys, so the two are
        # separate literals kept equal by this check rather than by an import.
        self.assertEqual(COV_METRICS, coverage_sets.COVERAGE_METRICS)

    def test_container_entrypoints_import_with_only_shipped_files(self) -> None:
        '''Verify the workers load from the file set the runtime image receives.'''
        shipped = ('coverage_sets.py', 'coverage_worker.py', 'run_fuzzer.py')
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            source_dir = Path(coverage_sets.__file__).parent
            for name in shipped:
                shutil.copy2(source_dir / name, root / name)
            result = subprocess.run(
                [sys.executable, '-E', '-S', '-c', 'import coverage_worker'],
                cwd=root,
                check=False,
                capture_output=True,
                text=True,
            )

        self.assertEqual(
            0,
            result.returncode,
            f'Container entrypoints need a file the runtime image does not ship:\n{result.stderr}',
        )

    def test_coverage_set_observes_requested_counter_mode_from_build(self) -> None:
        '''Verify coverage artifacts derive provenance from coverage build output.'''
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            metadata_path = root / 'coverage-build.json'
            artifact_path = root / 'coverage-sets.json'
            with patch.dict('os.environ', {}, clear=True), \
                 patch.object(coverage_build, 'COVERAGE_BUILD_METADATA_PATH', metadata_path), \
                 patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', metadata_path), \
                 patch.object(coverage_build.subprocess, 'check_output', return_value='clang version 18.1.3\n'), \
                 patch.object(coverage_build.utils, 'get_build_env', return_value={}), \
                 patch.object(coverage_build.utils, 'apply_configured_env'), \
                 patch.object(coverage_build, 'link_profile_hook_into_libfuzzer'), \
                 patch.object(coverage_build.utils, 'build_benchmark'):
                coverage_build.build()
                coverage_sets.write_coverage_sets(artifact_path, {}, {}, {})
                cflags, cxxflags = os.environ['CFLAGS'], os.environ['CXXFLAGS']
            artifact = json.loads(artifact_path.read_text(encoding='utf-8'))

        provenance = artifact['measurement_provenance']
        self.assertEqual('atomic', provenance['requested_counter_update_mode'])
        self.assertEqual('explicit_flag', provenance['requested_counter_update_mode_source'])
        self.assertEqual('recorded', provenance['coverage_build']['status'])
        self.assertEqual(cflags, provenance['coverage_build']['cflags'])
        self.assertEqual(cxxflags, provenance['coverage_build']['cxxflags'])
        self.assertEqual('clang version 18.1.3', provenance['coverage_build']['clang_version'])

    def test_coverage_set_records_unknown_when_build_provenance_is_missing(self) -> None:
        '''Verify missing build metadata warns and never claims atomic counters.'''
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            artifact_path = root / 'coverage-sets.json'
            with patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', root / 'missing.json'), \
                 self.assertLogs(coverage_sets.LOG, level='WARNING') as logs:
                coverage_sets.write_coverage_sets(artifact_path, {}, {}, {})
            artifact = json.loads(artifact_path.read_text(encoding='utf-8'))

        provenance = artifact['measurement_provenance']
        self.assertEqual('unknown', provenance['requested_counter_update_mode'])
        self.assertEqual('unavailable', provenance['requested_counter_update_mode_source'])
        self.assertEqual('unknown', provenance['coverage_build']['status'])
        self.assertIn('Coverage build provenance is unavailable', logs.output[0])

    def test_corrupt_coverage_set_is_unknown_instead_of_empty(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            artifact_path = Path(tmp_dir) / 'coverage-sets.json'
            artifact_path.write_text('{broken', encoding='utf-8')

            with self.assertLogs(coverage_sets.LOG, level='WARNING'):
                covered = coverage_sets.read_covered_keys(artifact_path, 'branches')

        self.assertIsNone(covered)

    def test_version_one_coverage_set_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            artifact_path = Path(tmp_dir) / 'coverage-sets.json'
            artifact_path.write_text(
                json.dumps(
                    {
                        'version': 1,
                        'type': 'fuzzmeter.coverage.sets',
                        'metrics': {'branches': [1]},
                    }
                ),
                encoding='utf-8',
            )

            with self.assertLogs(coverage_sets.LOG, level='WARNING'):
                covered = coverage_sets.read_covered_keys(artifact_path, 'branches')

        self.assertIsNone(covered)

    def test_version_two_coverage_set_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            artifact_path = Path(tmp_dir) / 'coverage-sets.json'
            artifact_path.write_text(
                json.dumps(
                    {
                        'version': 2,
                        'type': 'fuzzmeter.coverage.sets',
                        'metrics': {'branches': {'element_set': {}}},
                    }
                ),
                encoding='utf-8',
            )

            with self.assertLogs(coverage_sets.LOG, level='WARNING'):
                covered = coverage_sets.read_covered_keys(artifact_path, 'branches')

        self.assertIsNone(covered)

    def test_branch_directions_round_trip_as_distinct_elements(self) -> None:
        '''True-only and false-only executions remain distinct after artifact I/O.'''
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            true_path = root / 'true.json'
            false_path = root / 'false.json'
            with patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', root / 'missing.json'):
                coverage_sets.write_coverage_sets(
                    true_path,
                    {},
                    {},
                    coverage_sets.coverage_metrics_from_export(_function_export()),
                )
                coverage_sets.write_coverage_sets(
                    false_path,
                    {},
                    {},
                    coverage_sets.coverage_metrics_from_export(
                        _function_export(true_count=0, false_count=1),
                    ),
                )
            true_keys = coverage_sets.read_covered_keys(true_path, 'branches')
            false_keys = coverage_sets.read_covered_keys(false_path, 'branches')

        self.assertEqual(1, len(true_keys))
        self.assertEqual(1, len(false_keys))
        self.assertNotEqual(true_keys, false_keys)
        self.assertEqual(1, len(true_keys - false_keys))
        self.assertEqual(1, len(false_keys - true_keys))

    def test_branch_identity_survives_function_reordering_and_filtering(self) -> None:
        '''Function-array positions never participate in branch identities.'''
        covered = _function_export()['data'][0]['functions'][0]
        uncovered = {
            'name': '_Z5noisev',
            'filenames': ['/src/noise.cc'],
            'count': 0,
            'regions': [[2, 1, 3, 2, 0, 0, 0, 0]],
            'branches': [[2, 3, 2, 9, 0, 0, 0, 0, 0]],
        }
        reordered = {'data': [{'files': [], 'functions': [uncovered, covered]}]}
        filtered = {'data': [{'files': [], 'functions': [covered]}]}

        reordered_keys = coverage_sets.coverage_metrics_from_export(reordered)['branches']
        filtered_keys = coverage_sets.coverage_metrics_from_export(filtered)['branches']

        self.assertEqual(filtered_keys, reordered_keys)

    def test_template_instantiations_have_distinct_branch_identities(self) -> None:
        '''Clang linkage names discriminate template instantiations at one source line.'''
        export_obj = _function_export()
        export_obj['data'][0]['functions'].append(
            _function_export(name='_Z6chooseIdEvT_')['data'][0]['functions'][0]
        )

        branch_keys = coverage_sets.coverage_metrics_from_export(export_obj)['branches']
        function_keys = coverage_sets.coverage_metrics_from_export(export_obj)['functions']

        self.assertEqual(2, len(branch_keys))
        self.assertEqual(2, len(function_keys))

    def test_malformed_branch_count_is_rejected(self) -> None:
        '''Invalid export counts cannot silently turn into uncovered branches.'''
        with self.assertRaisesRegex(ValueError, 'count is not numeric'):
            coverage_sets.coverage_metrics_from_export(_function_export(true_count='broken'))

    def test_coverage_sets_ignore_segment_flags_and_region_metadata(self) -> None:
        '''Only execution counts establish coverage, not flags or file IDs.'''
        export_obj = _function_export(true_count=0)
        data = export_obj['data'][0]
        data['files'] = [{
            'filename': '/src/template.cc',
            'segments': [[10, 1, 0, True, True, True]],
        }]
        function = data['functions'][0]
        function['count'] = 0
        function['filenames'].append('/src/header.h')
        function['regions'] = [[10, 1, 12, 2, 0, 1, 1, 1]]

        self.assertEqual(
            {metric: [] for metric in COV_METRICS},
            coverage_sets.coverage_metrics_from_export(export_obj),
        )

        data['files'][0]['segments'][0][2] = 1
        function['regions'][0][4] = 1
        metrics = coverage_sets.coverage_metrics_from_export(export_obj)
        for metric in ('lines', 'regions', 'functions'):
            self.assertEqual(1, len(metrics[metric]), metric)

    def test_per_instantiation_branch_summary_counts_every_function(self) -> None:
        '''Template instantiations contribute their own two branch directions.'''
        export_obj = _function_export()
        export_obj['data'][0]['functions'].extend(
            [
                _function_export(
                    name='_Z6chooseIdEvT_',
                    true_count=1,
                    false_count=1,
                )['data'][0]['functions'][0],
                _function_export(
                    name='_Z6chooseIcEvT_',
                    true_count=0,
                    false_count=1,
                )['data'][0]['functions'][0],
            ]
        )

        summary = coverage_sets.branch_summary_from_export(export_obj)

        self.assertEqual(
            {'cov_branches_covered': 4, 'cov_branches_total': 6},
            summary,
        )

    def test_coverage_set_identifies_clang_default_counter_mode(self) -> None:
        '''Verify absent profile update flags are recorded as Clang's single default.'''
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            metadata_path = root / 'coverage-build.json'
            metadata_path.write_text(
                json.dumps(
                    {
                        'requested_cflags': '-O3',
                        'requested_cxxflags': '-O3',
                        'clang_version': 'clang version 18.1.3',
                    }
                ),
                encoding='utf-8',
            )
            artifact_path = root / 'coverage-sets.json'
            with patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', metadata_path):
                coverage_sets.write_coverage_sets(artifact_path, {}, {}, {})
            artifact = json.loads(artifact_path.read_text(encoding='utf-8'))

        provenance = artifact['measurement_provenance']
        self.assertEqual('single', provenance['requested_counter_update_mode'])
        self.assertEqual('clang_default', provenance['requested_counter_update_mode_source'])

    def test_coverage_artifact_separates_report_export_and_set_definitions(self) -> None:
        report = '''
Filename    Regions    Missed Regions    Cover    Functions    Missed Functions    Executed    Lines    Missed Lines    Cover    Branches    Missed Branches    Cover
TOTAL       2          1                 50.00%   1            0                   100.00%      11       0               100.00%  4           2                  50.00%
'''
        export_obj = {
            'data': [
                {
                    'files': [
                        {
                            'filename': '/src/target.c',
                            'branches': [],
                            'functions': [],
                            'segments': [[10, 1, 1], [20, 1, 0]],
                        }
                    ],
                    'functions': [],
                    'totals': {
                        'branches': {'count': 0, 'covered': 0},
                        'functions': {'count': 0, 'covered': 0},
                        'lines': {'count': 11, 'covered': 11},
                        'regions': {'count': 1, 'covered': 1},
                    },
                }
            ]
        }

        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            artifact_path = root / 'coverage-sets.json'
            metadata_path = root / 'coverage-build.json'
            metadata_path.write_text(
                json.dumps(
                    {
                        'requested_cflags': '-fprofile-update=atomic',
                        'requested_cxxflags': '-fprofile-update=atomic',
                        'clang_version': 'clang version 18.1.3',
                    }
                ),
                encoding='utf-8',
            )
            cfg = coverage_worker.WorkerConfig(
                cov_bin=root / 'target',
                out_dir=root,
                work_dir=root / 'work',
                input_list=Path(),
                profdata=root / 'merged.profdata',
                coverage_sets=artifact_path,
                skip_html=True,
            )
            with patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', metadata_path), \
                 patch.object(
                     coverage_worker,
                     '_run',
                     side_effect=[
                         subprocess.CompletedProcess(args=['llvm-cov', 'report'], returncode=0, stdout=report, stderr=''),
                         subprocess.CompletedProcess(
                             args=['llvm-cov', 'export'],
                             returncode=0,
                             stdout=json.dumps(export_obj),
                             stderr='',
                         ),
                         subprocess.CompletedProcess(
                             args=['llvm-cov', 'export'],
                             returncode=0,
                             stdout=json.dumps(export_obj),
                             stderr='',
                         ),
                     ],
                 ) as run:
                coverage_worker._write_coverage_outputs(cfg)

            artifact = json.loads(artifact_path.read_text(encoding='utf-8'))
            line_metric = artifact['metrics']['lines']
            covered_lines = coverage_sets.read_covered_keys(artifact_path, 'lines')
            commands = [call.args[0] for call in run.call_args_list]
            standalone_provenance = json.loads(
                (root / 'measurement-provenance.json').read_text(encoding='utf-8')
            )

        self.assertEqual(5, artifact['version'])
        self.assertEqual(
            {
                'definition': 'llvm-cov-report-total',
                'covered_count': 11,
                'total_count': 11,
            },
            line_metric['authoritative_scalar'],
        )
        self.assertEqual(
            {
                'definition': 'llvm-cov-report-total',
                'covered_count': 11,
                'total_count': 11,
            },
            line_metric['report_scalar'],
        )
        self.assertEqual(
            {
                'definition': 'llvm-cov-export-totals',
                'covered_count': 11,
                'total_count': 11,
            },
            line_metric['export_summary'],
        )
        self.assertEqual('hashed-covered-segment-start-lines', line_metric['element_set']['definition'])
        self.assertEqual(1, line_metric['element_set']['element_count'])
        self.assertNotIn('total_count', line_metric['element_set'])
        self.assertEqual(1, len(covered_lines))
        provenance = artifact['measurement_provenance']['llvm_cov']
        self.assertEqual([f'-instr-profile={cfg.profdata}'], provenance['report_flags'])
        self.assertEqual([f'-instr-profile={cfg.profdata}', '-skip-expansions'], provenance['branch_export_flags'])
        self.assertTrue(provenance['branch_population_aligned'])
        self.assertEqual(
            [f'-instr-profile={cfg.profdata}', '-region-coverage-gt=0', '-skip-expansions'],
            provenance['export_flags'],
        )
        self.assertFalse(provenance['populations_aligned'])
        measurement = artifact['measurement_provenance']
        self.assertEqual(2, measurement['schema_version'])
        self.assertEqual(5, measurement['branch_definition_version'])
        self.assertEqual(
            'llvm-cov-export-per-instantiation-branches',
            measurement['branch_counting_definition'],
        )
        self.assertEqual('unknown', measurement['measurement']['mode'])
        self.assertEqual(
            measurement,
            standalone_provenance,
        )
        self.assertEqual(['llvm-cov', 'report'], commands[0][:2])
        self.assertEqual(['llvm-cov', 'export'], commands[1][:2])
        self.assertEqual(['llvm-cov', 'export'], commands[2][:2])

    def test_worker_uses_per_instantiation_branches_and_retains_report_total(self) -> None:
        report = '''
Filename    Regions    Missed Regions    Cover    Functions    Missed Functions    Executed    Lines    Missed Lines    Cover    Branches    Missed Branches    Cover
TOTAL       1          0                 100.00%  3            0                   100.00%      3        0               100.00%  2           1                  50.00%
'''
        export_obj = _function_export()
        export_obj['data'][0]['functions'].extend(
            [
                _function_export(name='_Z6chooseIdEvT_', true_count=1, false_count=1)['data'][0]['functions'][0],
                _function_export(name='_Z6chooseIcEvT_', true_count=0, false_count=1)['data'][0]['functions'][0],
            ]
        )
        export_obj['data'][0]['totals'] = {
            metric: {'count': 0, 'covered': 0}
            for metric in coverage_sets.COVERAGE_METRICS
        }

        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            artifact_path = root / 'coverage-sets.json'
            cfg = coverage_worker.WorkerConfig(
                cov_bin=root / 'target',
                out_dir=root,
                work_dir=root / 'work',
                input_list=Path(),
                profdata=root / 'merged.profdata',
                coverage_sets=artifact_path,
                skip_html=True,
            )
            def completed(stdout):
                return subprocess.CompletedProcess(
                    args=['llvm-cov'], returncode=0, stdout=stdout, stderr=''
                )
            with patch.object(coverage_sets, 'COVERAGE_BUILD_METADATA_PATH', root / 'missing.json'), \
                 patch.object(
                     coverage_worker,
                     '_run',
                     side_effect=[
                         completed(report),
                         completed(json.dumps(export_obj)),
                         completed(json.dumps(export_obj)),
                     ],
                 ):
                coverage_worker._write_coverage_outputs(cfg)

            artifact = json.loads(artifact_path.read_text(encoding='utf-8'))
            summary = json.loads((root / 'summary.json').read_text(encoding='utf-8'))

        branches = artifact['metrics']['branches']
        self.assertEqual(4, summary['cov_branches_covered'])
        self.assertEqual(6, summary['cov_branches_total'])
        self.assertEqual(
            {
                'definition': 'llvm-cov-export-per-instantiation-branches',
                'covered_count': 4,
                'total_count': 6,
            },
            branches['authoritative_scalar'],
        )
        self.assertEqual(
            {
                'definition': 'llvm-cov-report-total',
                'covered_count': 1,
                'total_count': 2,
            },
            branches['report_scalar'],
        )

    def test_coverage_summary_uses_real_total_after_total_prefixed_file(self) -> None:
        report = '''
Filename                               Regions    Missed Regions     Cover   Functions  Missed Functions  Executed       Lines      Missed Lines     Cover    Branches   Missed Branches     Cover
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/src/alpha.c                                 10                 1    90.00%           4                 1    75.00%          20                 2    90.00%           8                 3    62.50%
/src/TOTALS.c                                99                88    11.11%          77                66    14.29%          55                44    20.00%          33                22    33.33%
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
TOTAL                                        31                 5    83.87%           8                 2    75.00%         100                25    75.00%          40                30    25.00%
'''

        summary = coverage_worker._coverage_summary_from_report(report)

        self.assertEqual(31, summary['cov_regions_total'])
        self.assertEqual(26, summary['cov_regions_covered'])

    def test_coverage_summary_rejects_extra_total_column(self) -> None:
        report = '''
Filename    Regions    Missed Regions    Cover    Functions    Missed Functions    Executed    Lines    Missed Lines    Cover    Branches    Missed Branches    Cover
TOTAL       31         5                 83.87%   8            2                   75.00%      100      25              75.00%   40          30                 25.00%   999
'''

        with self.assertRaisesRegex(ValueError, 'TOTAL row has 13 columns, expected 12'):
            coverage_worker._coverage_summary_from_report(report)

    def test_coverage_summary_parses_all_counts_from_real_header(self) -> None:
        report = '''
Filename                               Regions    Missed Regions     Cover   Functions  Missed Functions  Executed       Lines      Missed Lines     Cover    Branches   Missed Branches     Cover
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/src/alpha.c                                 10                 1    90.00%           4                 1    75.00%          20                 2    90.00%           8                 3    62.50%
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
TOTAL                                        31                 5    83.87%           8                 2    75.00%         100                25    75.00%          40                30    25.00%
'''

        summary = coverage_worker._coverage_summary_from_report(report)

        self.assertEqual(
            {
                'cov_regions_total': 31,
                'cov_regions_covered': 26,
                'cov_functions_total': 8,
                'cov_functions_covered': 6,
                'cov_lines_total': 100,
                'cov_lines_covered': 75,
                'cov_branches_total': 40,
                'cov_branches_covered': 10,
            },
            summary,
        )

    def test_execute_one_input_preserves_binary_stdin(self) -> None:
        input_bytes = b'\xff\xfe\x00\x80abc'
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            input_path = root / 'input'
            input_path.write_bytes(input_bytes)
            replayed_path = root / 'replayed'
            target = root / 'target'
            target.write_text(
                f'#!{sys.executable}\n'
                'import pathlib\n'
                'import sys\n'
                f'pathlib.Path({str(replayed_path)!r}).write_bytes(sys.stdin.buffer.read())\n'
                'sys.stdout.buffer.write(b"\\xfflog")\n',
                encoding='utf-8',
            )
            target.chmod(target.stat().st_mode | 0o111)
            profraws_dir = root / 'profraws'
            profraws_dir.mkdir()
            cfg = coverage_worker.WorkerConfig(
                cov_bin=target,
                input_mode='stdin',
                out_dir=root / 'out',
                work_dir=root / 'work',
                input_list=Path(),
                profdata=root / 'merged.profdata',
                timeout_s=5.0,
            )

            result = coverage_worker._execute_one_input(cfg, str(input_path), 0, profraws_dir, timeout_s=5.0)
            replayed_bytes = replayed_path.read_bytes()

        self.assertEqual(input_bytes, replayed_bytes)
        self.assertEqual(0, result['returncode'])
        self.assertEqual('\ufffdlog', result['stdout'])

    def test_batch_mode_runs_inputs_sequentially_and_writes_diagnostics_without_jobs(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            input_list = root / 'inputs.txt'
            input_list.write_text('/inputs/a\n/inputs/b\n', encoding='utf-8')
            out_dir = root / 'out'
            out_dir.mkdir()
            work_dir = root / 'work'
            cfg = coverage_worker.WorkerConfig(
                cov_bin=root / 'target',
                input_mode='file',
                out_dir=out_dir,
                work_dir=work_dir,
                input_list=input_list,
                prof_list=Path(),
                profdata=root / 'merged.profdata',
                batch_profdata=root / 'batch.profdata',
                coverage_sets=None,
                timeout_s=2.5,
            )
            calls = []

            def execute_one(_cfg, input_path, index, profraws_dir, *, timeout_s):
                calls.append((input_path, index, profraws_dir, timeout_s))
                return {
                    'index': index,
                    'input': input_path,
                    'status': 'missing_profraw',
                    'returncode': 0,
                    'profraws': [],
                    'stdout': '',
                    'stderr': '',
                }

            with patch.object(coverage_worker, '_execute_one_input', side_effect=execute_one), \
                 patch.object(coverage_worker, '_merge_profiles') as merge_profiles:
                coverage_worker._run_batch_mode(cfg)

            diagnostics = json.loads((out_dir / 'input_exec_diagnostics.json').read_text(encoding='utf-8'))

        self.assertEqual(
            [
                ('/inputs/a', 0, work_dir / 'worker_tmp', 2.5),
                ('/inputs/b', 1, work_dir / 'worker_tmp', 2.5),
            ],
            calls,
        )
        self.assertEqual(2, diagnostics['attempted'])
        self.assertEqual(2.5, diagnostics['timeout_s'])
        self.assertNotIn('jobs', diagnostics)
        self.assertEqual({'missing_profraw': 2}, diagnostics['status_counts'])
        merge_profiles.assert_not_called()

    def _replay_target(self, root: Path, body: str) -> Path:
        '''Write a stand-in for the sanitized coverage build that writes a profile on every run.'''
        target = root / 'target'
        target.write_text(
            f'#!{sys.executable}\n'
            'import hashlib, os, sys\n'
            'path = os.environ["LLVM_PROFILE_FILE"].replace("%p", str(os.getpid())).replace("%m", "0")\n'
            'os.makedirs(os.path.dirname(path), exist_ok=True)\n'
            'open(path, "w").close()\n'
            f'{body}',
            encoding='utf-8',
        )
        target.chmod(target.stat().st_mode | 0o111)
        return target

    def _batch_config(self, root: Path, target: Path, *, input_mode: str, crash_inputs: bool) -> coverage_worker.WorkerConfig:
        inputs = []
        for name in ('a', 'b', 'c'):
            inputs.append(root / 'inputs' / name)
            inputs[-1].parent.mkdir(parents=True, exist_ok=True)
            inputs[-1].write_bytes(name.encode())
        input_list = root / 'inputs.txt'
        input_list.write_text(''.join(f'{path}\n' for path in inputs), encoding='utf-8')
        (root / 'out').mkdir()
        return coverage_worker.WorkerConfig(
            cov_bin=target,
            input_mode=input_mode,
            out_dir=root / 'out',
            work_dir=root / 'work',
            input_list=input_list,
            crash_inputs=crash_inputs,
            profdata=root / 'merged.profdata',
            batch_profdata=root / 'batch.profdata',
            timeout_s=1.5,
        )

    def test_crash_inputs_are_reported_with_their_coverage_and_time_for_their_reports(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = self._replay_target(
                root,
                'sys.stderr.write(os.environ["ASAN_OPTIONS"])\n'
                'sys.stderr.flush()\n'
                'if open(sys.argv[1], "rb").read() != b"b":\n'
                '    os.abort()\n',
            )
            cfg = self._batch_config(root, target, input_mode='file', crash_inputs=True)

            with patch.object(coverage_worker, '_execute_one_input', wraps=coverage_worker._execute_one_input) as execute_one, \
                 patch.object(coverage_worker, '_merge_profiles') as merge_profiles:
                coverage_worker._run_batch_mode(cfg)
            crashes = json.loads((cfg.out_dir / coverage_worker.CRASHES_FILE).read_text(encoding='utf-8'))

        # Every crash is reported, also the one that does not reproduce; the host tells them apart.
        self.assertEqual([(0, -signal.SIGABRT), (1, 0), (2, -signal.SIGABRT)],
                         [(crash['index'], crash['returncode']) for crash in crashes])
        self.assertIn('abort_on_error=1', crashes[0]['stderr'])
        self.assertEqual({1.5 + coverage_worker.REPORT_SLACK_S},
                         {call.kwargs['timeout_s'] for call in execute_one.call_args_list})
        self.assertEqual(['i00000000', 'i00000001', 'i00000002'],
                         [Path(path).name.split('.')[0] for path in merge_profiles.call_args.kwargs['inputs']])

    def test_corpus_inputs_are_reported_only_when_their_run_ends_by_a_signal(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = self._replay_target(
                root,
                'content = open(sys.argv[1], "rb").read()\n'
                'if content == b"a":\n'
                '    sys.exit(1)\n'
                'if content == b"b":\n'
                '    os.abort()\n',
            )
            cfg = self._batch_config(root, target, input_mode='file', crash_inputs=False)

            with patch.object(coverage_worker, '_merge_profiles'):
                coverage_worker._run_batch_mode(cfg)
            crashes = json.loads((cfg.out_dir / coverage_worker.CRASHES_FILE).read_text(encoding='utf-8'))

        self.assertEqual([(1, -signal.SIGABRT)], [(crash['index'], crash['returncode']) for crash in crashes])

    def test_inprocess_merge_reruns_the_inputs_it_saved_as_crashes_for_their_reports(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            target = self._replay_target(
                root,
                'if "-merge=1" in sys.argv:\n'
                '    prefix = [a for a in sys.argv if a.startswith("-artifact_prefix=")][0].split("=", 1)[1]\n'
                '    open(prefix + "crash-" + hashlib.sha1(b"b").hexdigest(), "wb").write(b"b")\n'
                '    open(prefix + "timeout-" + hashlib.sha1(b"c").hexdigest(), "wb").write(b"c")\n'
                '    sys.exit(0)\n'
                'sys.stderr.write(" ".join(sys.argv[1:]))\n'
                'sys.stderr.flush()\n'
                'os.abort()\n',
            )
            cfg = self._batch_config(root, target, input_mode='in_process', crash_inputs=False)

            with patch.object(coverage_worker, '_merge_profiles') as merge_profiles:
                coverage_worker._run_batch_mode(cfg)
            crashes = json.loads((cfg.out_dir / coverage_worker.CRASHES_FILE).read_text(encoding='utf-8'))

        self.assertEqual([(1, -signal.SIGABRT)], [(crash['index'], crash['returncode']) for crash in crashes])
        self.assertEqual(f'-timeout=2 {root / "inputs" / "b"}', crashes[0]['stderr'])
        # The merge already holds the coverage of the crashing input; its rerun adds none.
        self.assertEqual(['batch000000'], [Path(path).name.split('.')[0] for path in merge_profiles.call_args.kwargs['inputs']])

    def test_hung_inprocess_merge_falls_back_to_replaying_inputs_one_by_one(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            inputs = []
            for name in ('a', 'b'):
                inputs.append(str(root / name))
                Path(inputs[-1]).write_bytes(name.encode())
            # Stand-in for a libFuzzer binary: the merge leaves a child behind that never exits,
            # like an inner process stuck in its timeout handler, while a single input runs normally.
            target = root / 'target'
            target.write_text(
                f'#!{sys.executable}\n'
                'import os, subprocess, sys, time\n'
                'if "-merge=1" in sys.argv:\n'
                '    subprocess.Popen(["sh", "-c", "sleep 600"])\n'
                '    time.sleep(600)\n'
                'path = os.environ["LLVM_PROFILE_FILE"].replace("%p", str(os.getpid())).replace("%m", "0")\n'
                'open(path, "w").close()\n',
                encoding='utf-8',
            )
            target.chmod(target.stat().st_mode | 0o111)
            profraws_dir = root / 'work' / 'worker_tmp'
            profraws_dir.mkdir(parents=True)
            (profraws_dir / 'batch000000.1.0.tmp').write_text('', encoding='utf-8')
            cfg = coverage_worker.WorkerConfig(
                cov_bin=target,
                input_mode='in_process',
                out_dir=root / 'out',
                work_dir=root / 'work',
                profdata=root / 'merged.profdata',
                timeout_s=1.0,
            )

            with patch.object(coverage_worker, 'INPROCESS_BATCH_SLACK_S', 0):
                results = coverage_worker._execute_inprocess_batch(cfg, inputs, profraws_dir)

            profraws = sorted(path.name.split('.')[0] for path in profraws_dir.glob('*.tmp'))

        self.assertEqual(inputs, [result['input'] for result in results])
        self.assertEqual(['ok', 'ok'], [result['status'] for result in results])
        self.assertEqual(['i00000000', 'i00000001'], profraws)

    def _inprocess_batch_fixture(self, root: Path, merge_body: str) -> tuple[coverage_worker.WorkerConfig, list[str], Path]:
        inputs = []
        for name in ('a', 'b'):
            inputs.append(str(root / name))
            Path(inputs[-1]).write_bytes(name.encode())
        target = root / 'target'
        target.write_text(
            f'#!{sys.executable}\n'
            'import os, sys, time\n'
            'path = os.environ["LLVM_PROFILE_FILE"].replace("%p", str(os.getpid())).replace("%m", "0")\n'
            'if "-merge=1" in sys.argv:\n'
            '    control = [a for a in sys.argv if a.startswith("-merge_control_file=")][0].split("=", 1)[1]\n'
            f'{merge_body}'
            'open(path, "w").close()\n',
            encoding='utf-8',
        )
        target.chmod(target.stat().st_mode | 0o111)
        profraws_dir = root / 'work' / 'worker_tmp'
        profraws_dir.mkdir(parents=True)
        cfg = coverage_worker.WorkerConfig(
            cov_bin=target,
            input_mode='in_process',
            out_dir=root / 'out',
            work_dir=root / 'work',
            profdata=root / 'merged.profdata',
            timeout_s=1.0,
        )
        return cfg, inputs, profraws_dir

    def test_inprocess_merge_that_keeps_progressing_is_not_cut_off(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            # Takes longer than the idle limit overall, but writes its control file all along.
            cfg, inputs, profraws_dir = self._inprocess_batch_fixture(
                root,
                '    for _ in range(6):\n'
                '        open(control, "a").write("x")\n'
                '        time.sleep(0.5)\n',
            )

            with patch.object(coverage_worker, 'INPROCESS_BATCH_SLACK_S', 0):
                results = coverage_worker._execute_inprocess_batch(cfg, inputs, profraws_dir)

        self.assertEqual(1, len(results))
        self.assertEqual(f'<batch:{len(inputs)}>', results[0]['input'])

    def test_inprocess_merge_that_stalls_after_progress_falls_back_to_one_by_one(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            cfg, inputs, profraws_dir = self._inprocess_batch_fixture(
                root,
                '    open(control, "a").write("x")\n'
                '    time.sleep(600)\n',
            )

            with patch.object(coverage_worker, 'INPROCESS_BATCH_SLACK_S', 0):
                results = coverage_worker._execute_inprocess_batch(cfg, inputs, profraws_dir)

        self.assertEqual(inputs, [result['input'] for result in results])

    def test_worker_records_its_memory_peak(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            out_dir = Path(tmp_dir)
            coverage_worker._write_resource_usage(out_dir)
            usage = json.loads((out_dir / coverage_worker.RESOURCE_USAGE_FILE).read_text(encoding='utf-8'))

        # The host reads the file under its own name for it; the entrypoint cannot import it.
        self.assertEqual(coverage_measure.RESOURCE_USAGE_FILE, coverage_worker.RESOURCE_USAGE_FILE)
        self.assertIsInstance(usage['peak_rss_bytes'], int)
        self.assertGreater(usage['peak_rss_bytes'], 0)

    def test_finalize_mode_without_profdata_fails(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            out_dir = root / 'out'
            out_dir.mkdir()
            work_dir = root / 'work'
            work_dir.mkdir()
            prof_list = root / 'profiles.txt'
            prof_list.write_text('\n', encoding='utf-8')
            cfg = coverage_worker.WorkerConfig(
                cov_bin=root / 'target',
                out_dir=out_dir,
                work_dir=work_dir,
                input_list=Path(),
                profdata=root / 'missing.profdata',
                coverage_sets=None,
                prof_list=prof_list,
            )

            with self.assertRaisesRegex(RuntimeError, 'Merged coverage profile is unavailable'):
                coverage_worker._run_finalize_mode(cfg)

            self.assertFalse((out_dir / 'summary.json').exists())

    def test_write_coverage_outputs_skips_html_when_skip_env_is_present(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            out_dir = root / 'out'
            out_dir.mkdir()
            profdata = root / 'merged.profdata'
            profdata.write_text('profile\n', encoding='utf-8')
            cfg = coverage_worker.WorkerConfig(
                cov_bin=root / 'target',
                out_dir=out_dir,
                work_dir=root / 'work',
                input_list=Path(),
                profdata=profdata,
                coverage_sets=None,
            )

            with patch.dict(coverage_worker.os.environ, {'FM_SKIP_HTML': '0'}, clear=False), \
                 patch.object(
                     coverage_worker,
                     '_run',
                     side_effect=[
                         subprocess.CompletedProcess(
                             args=['llvm-cov'],
                             returncode=0,
                             stdout=(
                             'Filename    Regions    Missed Regions    Cover    Functions    '
                             'Missed Functions    Executed    Lines    Missed Lines    Cover    '
                             'Branches    Missed Branches    Cover\n'
                             'TOTAL       1          0                 100.00%   1            '
                             '0                   100.00%      1        0               100.00%   '
                             '0           0                  -\n'
                             ),
                             stderr='',
                         ),
                         subprocess.CompletedProcess(
                             args=['llvm-cov'],
                             returncode=0,
                             stdout=json.dumps({'data': [{'functions': []}]}),
                             stderr='',
                         ),
                     ],
                 ) as run:
                coverage_worker._write_coverage_outputs(cfg)

            commands = [call.args[0] for call in run.call_args_list]

        self.assertEqual(2, len(commands))
        self.assertEqual(['llvm-cov', 'report'], commands[0][:2])
        self.assertEqual(['llvm-cov', 'export'], commands[1][:2])

    def test_run_raises_runtime_error_and_writes_command_output(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            out_dir = Path(tmp_dir)

            with patch.object(
                coverage_worker.subprocess,
                'run',
                return_value=subprocess.CompletedProcess(args=['tool'], returncode=2, stdout='out', stderr='err'),
            ):
                with self.assertRaises(RuntimeError):
                    coverage_worker._run(['tool'], out_dir=out_dir, label='tool')

            stdout = (out_dir / 'tool.stdout.txt').read_text(encoding='utf-8')
            stderr = (out_dir / 'tool.stderr.txt').read_text(encoding='utf-8')

        self.assertEqual('out', stdout)
        self.assertEqual('err', stderr)

    def test_run_persists_successful_tool_stderr_and_diagnostics(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            bin_dir = root / 'bin'
            bin_dir.mkdir()
            tool = bin_dir / 'llvm-profdata'
            tool.write_text(
                f'#!{sys.executable}\n'
                'import sys\n'
                'sys.stderr.write("malformed instrumentation profile data\\n")\n',
                encoding='utf-8',
            )
            tool.chmod(tool.stat().st_mode | 0o111)
            out_dir = root / 'out'
            out_dir.mkdir()

            with patch.dict(os.environ, {'PATH': f'{bin_dir}{os.pathsep}{os.environ["PATH"]}'}):
                coverage_worker._run(
                    ['llvm-profdata', 'merge'],
                    out_dir=out_dir,
                    label='llvm_profdata_merge_test',
                )

            stderr = (out_dir / 'llvm_profdata_merge_test.stderr.txt').read_text(encoding='utf-8')
            diagnostics = json.loads((out_dir / 'tool_diagnostics.json').read_text(encoding='utf-8'))

        self.assertEqual('malformed instrumentation profile data\n', stderr)
        self.assertEqual(
            {
                'command': ['llvm-profdata', 'merge'],
                'returncode': 0,
                'stderr_line_count': 1,
                'warnings': ['malformed instrumentation profile data'],
            },
            diagnostics['llvm_profdata_merge_test'],
        )

    def test_run_records_timeout_before_raising(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            out_dir = Path(tmp_dir)
            timeout = subprocess.TimeoutExpired(
                cmd=['llvm-cov', 'show'],
                timeout=12,
                output='partial output',
                stderr='partial warning\n',
            )

            with patch.dict(os.environ, {'FM_LLVM_TOOL_TIMEOUT_S': '12'}), \
                 patch.object(coverage_worker.subprocess, 'run', side_effect=timeout):
                with self.assertRaisesRegex(RuntimeError, 'llvm_cov_show timed out after 12 seconds'):
                    coverage_worker._run(
                        ['llvm-cov', 'show'],
                        out_dir=out_dir,
                        label='llvm_cov_show',
                        check=False,
                    )

            diagnostics = json.loads((out_dir / 'tool_diagnostics.json').read_text(encoding='utf-8'))

        self.assertEqual(
            {
                'command': ['llvm-cov', 'show'],
                'returncode': None,
                'stderr_line_count': 1,
                'warnings': ['partial warning'],
                'timed_out': True,
            },
            diagnostics['llvm_cov_show'],
        )

    def test_run_truncates_rollup_warnings_and_skips_empty_stderr_file(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            out_dir = Path(tmp_dir)
            stderr = ''.join(f'warning {index}\n' for index in range(201))

            with patch.object(
                coverage_worker.subprocess,
                'run',
                side_effect=[
                    subprocess.CompletedProcess(args=['tool'], returncode=0, stdout='', stderr=stderr),
                    subprocess.CompletedProcess(args=['quiet-tool'], returncode=0, stdout='', stderr=''),
                ],
            ):
                coverage_worker._run(['tool'], out_dir=out_dir, label='tool')
                coverage_worker._run(['quiet-tool'], out_dir=out_dir, label='quiet_tool')

            diagnostics = json.loads((out_dir / 'tool_diagnostics.json').read_text(encoding='utf-8'))
            quiet_stderr_exists = (out_dir / 'quiet_tool.stderr.txt').exists()

        self.assertEqual(201, diagnostics['tool']['stderr_line_count'])
        self.assertEqual(200, len(diagnostics['tool']['warnings']))
        self.assertTrue(diagnostics['tool']['truncated'])
        self.assertFalse(quiet_stderr_exists)
        self.assertEqual([], diagnostics['quiet_tool']['warnings'])

    def test_run_logs_unchecked_failure(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            out_dir = Path(tmp_dir)

            with patch.object(
                coverage_worker.subprocess,
                'run',
                return_value=subprocess.CompletedProcess(args=['llvm-cov'], returncode=1, stdout='', stderr='failed'),
            ), self.assertLogs(coverage_worker.LOG, level='WARNING') as logs:
                coverage_worker._run(
                    ['llvm-cov', 'show'],
                    out_dir=out_dir,
                    label='llvm_cov_show',
                    check=False,
                )

        self.assertIn('llvm_cov_show failed rc=1', logs.output[0])


if __name__ == '__main__':
    unittest.main()
