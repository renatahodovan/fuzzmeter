# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Characterization tests for seed baseline coverage orchestration.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path
from unittest.mock import Mock, patch

from fuzzmeter.artifacts.seeds import measure_seed_baselines
from fuzzmeter.config import Benchmark, CampaignCase, CampaignConfig, CampaignSettings
from fuzzmeter.config.models import Fuzzer, FuzzTarget
from fuzzmeter.db import DB
from fuzzmeter.repro.coverage_state import seed_coverage_root
from tests.support.dbs import empty_run_db
from tests.support.trials import make_campaign_case


class CoverageBaselineTest(unittest.TestCase):
    '''Verify seed baseline coverage planning and persistence behavior.'''

    def test_measure_seed_baselines_skips_missing_and_empty_seed_roots_and_seedless_fuzzers(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            run_dir = Path(tmp_dir)
            for fuzzer in ('full', 'seedless'):
                _seed_root(run_dir, fuzzer, 'bench', 'target').mkdir(parents=True)
                (_seed_root(run_dir, fuzzer, 'bench', 'target') / 'seed.txt').write_text('seed\n', encoding='utf-8')
            _seed_root(run_dir, 'empty', 'bench', 'target').mkdir(parents=True)

            loader = Mock()
            loader.load.return_value.snapshot_preprocess_script.return_value = Path('/preprocess.py')

            campaign_config = CampaignConfig(
                settings=CampaignSettings(),
                cases=[
                    _case(fuzzer_id='missing', timeout_s=1.0),
                    _case(fuzzer_id='empty', timeout_s=2.0),
                    _case(fuzzer_id='full', timeout_s=3.5),
                    _case(fuzzer_id='seedless', timeout_s=3.5, runs_seeds=False),
                ],
            )
            with patch('fuzzmeter.artifacts.seeds.FuzzerLoader', return_value=loader), \
                 patch('fuzzmeter.artifacts.seeds.prepare_input_sets', return_value=[[]]) as prepare_inputs:
                measure_seed_baselines(
                    campaign_config=campaign_config,
                    db_path=run_dir / 'unused.db',
                    run_dir=run_dir,
                    run_id='run-id',
                    docker_runtime=Mock(),
                )

            seed_inputs = prepare_inputs.call_args.kwargs['input_sets']

        self.assertEqual(1, len(seed_inputs))
        self.assertEqual('full', seed_inputs[0].case.fuzzer.id)
        self.assertEqual(Path('/preprocess.py'), seed_inputs[0].snapshot_preprocess)

    def test_measure_seed_baseline_forwards_jobs_timeout_and_profile_paths(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            root = Path(tmp_dir)
            run_dir = root / 'run'
            run_dir.mkdir()
            case = make_campaign_case(
                fuzzer='fuzzer',
                benchmark='bench',
                fuzz_target='target',
                fuzz_target_timeout=4.0,
            )
            seed_root = run_dir / 'seed_corpora' / case.seed_dir_name / 'corpus'
            seed_root.mkdir(parents=True)
            (seed_root / 'a.txt').write_text('a\n', encoding='utf-8')
            (seed_root / 'nested').mkdir()
            (seed_root / 'nested' / 'b.txt').write_text('b\n', encoding='utf-8')
            db_path = root / 'run.db'
            empty_run_db(db_path)

            campaign_config = CampaignConfig(
                settings=CampaignSettings(parallel_jobs=5),
                cases=[case],
            )
            loader = Mock()
            loader.load.return_value.snapshot_preprocess_script.return_value = None

            with patch('fuzzmeter.artifacts.seeds.FuzzerLoader', return_value=loader), patch(
                'fuzzmeter.artifacts.seeds.prepare_input_sets',
                side_effect=_copy_prepared_inputs,
            ) as prepare_inputs, patch(
                'fuzzmeter.artifacts.seeds.execute_coverage_batches',
            ) as execute_batches, patch(
                'fuzzmeter.artifacts.seeds.merge_coverage_outputs',
                side_effect=_write_merge_outputs,
            ) as merge_outputs:
                measure_seed_baselines(
                    campaign_config=campaign_config,
                    db_path=db_path,
                    run_dir=run_dir,
                    run_id='run-id',
                    docker_runtime=Mock(),
                )

            execute_kwargs = execute_batches.call_args.kwargs
            merge_kwargs = merge_outputs.call_args.kwargs
            base_root = seed_coverage_root(run_dir, case)
            row = _seed_baseline_row(db_path)

        self.assertEqual(1, prepare_inputs.call_count)
        self.assertEqual(5, execute_kwargs['jobs'])
        self.assertEqual(1, len(execute_kwargs['batches']))
        self.assertEqual(8.0, execute_kwargs['batches'][0].timeout_s)
        self.assertEqual(
            [base_root / '_snapshot' / '.artifacts' / 'coverage' / 'batches' / 'batch_000000.profdata'],
            merge_kwargs['profile_inputs'],
        )
        self.assertEqual('coverage_seed/fuzzer/bench/target/html/index.html', row['coverage_html_dir'])
        self.assertEqual('coverage_seed/fuzzer/bench/target/coverage-sets.json', row['coverage_sets_json_rel'])
        self.assertEqual(7, row['cov_lines_covered'])
        self.assertEqual(11, row['cov_lines_total'])


def _case(*, fuzzer_id: str, timeout_s: float, runs_seeds: bool = True) -> CampaignCase:
    return CampaignCase(
        fuzzer=Fuzzer(id=fuzzer_id, name='plain', src_dir=Path('/fuzzers/plain'), runs_seeds=runs_seeds),
        fuzz_target=FuzzTarget(
            benchmark=Benchmark(name='bench', src_dir=Path('/benchmarks/bench'), config_path=Path('/benchmarks/bench/benchmark.yaml')),
            fuzz_target='target',
            input_mode='file',
            target_timeout_s=timeout_s,
        ),
    )


def _seed_root(run_dir: Path, fuzzer: str, benchmark: str, fuzz_target: str) -> Path:
    return run_dir / 'seed_corpora' / f'{fuzzer}__{benchmark}__{fuzz_target}' / 'corpus'


def _copy_prepared_inputs(**kwargs) -> list[list[Path]]:
    prepared = []
    for input_set in kwargs['input_sets']:
        input_set.input_dir.mkdir(parents=True, exist_ok=True)
        copied = []
        for input_file in input_set.input_files:
            dst = input_set.input_dir / input_file.rel_path
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(input_file.abs_src.read_bytes())
            copied.append(dst)
        prepared.append(copied)
    return prepared


def _write_merge_outputs(**kwargs) -> dict[str, int]:
    out_root = kwargs['out_root']
    (out_root / 'html').mkdir(parents=True)
    (out_root / 'html' / 'index.html').write_text('<html></html>\n', encoding='utf-8')
    (out_root / 'coverage-sets.json').write_text('{}\n', encoding='utf-8')
    return {
        'cov_lines_covered': 7,
        'cov_lines_total': 11,
    }


def _seed_baseline_row(db_path: Path) -> dict:
    with DB.open(db_path) as db:
        return db.q(
            '''
            SELECT coverage_html_dir,
                   coverage_sets_json_rel,
                   cov_lines_covered,
                   cov_lines_total
              FROM agg_snapshots
            '''
        )[0]


if __name__ == '__main__':
    unittest.main()
