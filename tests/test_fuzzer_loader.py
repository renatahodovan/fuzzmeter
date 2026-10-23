# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

"""Tests for loading external fuzzer entrypoints."""

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path

from fuzzmeter.fuzzers.loader import FuzzerLoader


class FuzzerLoaderTest(unittest.TestCase):
    def test_custom_metrics_preserve_the_adapter_payload(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            fuzzer_dir = Path(tmp) / 'metrics'
            run_dir = fuzzer_dir / 'run'
            run_dir.mkdir(parents=True)
            (run_dir / 'fuzz.py').write_text(
                'def get_custom_metrics(trial_root, *, snapshot_dir, cutoff_elapsed_s=None):\n'
                '    return {"nested": [1, "two"]}\n',
                encoding='utf-8',
            )

            payload = FuzzerLoader({'metrics': fuzzer_dir}).load('metrics').custom_metrics(
                Path('/trial'),
                snapshot_dir=Path('/snapshot'),
            )

        self.assertEqual({'nested': [1, 'two']}, payload)

    def test_libfuzzer_artifacts_of_timeouts_and_ooms_are_not_crashes(self) -> None:
        fuzzers_root = Path(__file__).resolve().parents[1] / 'fuzzers'

        output_paths = FuzzerLoader({'libfuzzer': fuzzers_root / 'libfuzzer'}).load('libfuzzer').output_paths_relative({})

        self.assertEqual((Path('crashes'),), output_paths.crashes_roots)
        self.assertEqual(('timeout-', 'oom-', 'slow-unit-'), output_paths.non_crash_prefixes)

    def test_instances_of_a_fuzzer_are_measured_as_one(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            fuzzer_dir = Path(tmp) / 'parallel'
            run_dir = fuzzer_dir / 'run'
            run_dir.mkdir(parents=True)
            (run_dir / 'fuzz.py').write_text(
                'def get_output_paths(live_out, runtime_config):\n'
                '    names = ["i%d" % index for index in range(runtime_config["instances"])]\n'
                '    return {\n'
                '        "corpus_root": [live_out / name / "queue" for name in names],\n'
                '        "crashes_root": [live_out / name / "crashes" for name in names],\n'
                '    }\n'
                '\n'
                'def get_stats(trial_root):\n'
                '    return [\n'
                '        {"execs_done": 100, "execs_per_sec": 10.5, "banner": "i0"},\n'
                '        {"execs_done": 200, "execs_per_sec": 20.0, "banner": "i1"},\n'
                '    ]\n',
                encoding='utf-8',
            )

            fuzzer = FuzzerLoader({'parallel': fuzzer_dir}).load('parallel')
            output_paths = fuzzer.output_paths_relative({'instances': 2})
            stats = fuzzer.stats(Path('/trial'))

        self.assertEqual((Path('i0/queue'), Path('i1/queue')), output_paths.corpus_roots)
        self.assertEqual((Path('i0/crashes'), Path('i1/crashes')), output_paths.crashes_roots)
        self.assertEqual((), output_paths.hangs_roots)
        self.assertEqual({'execs_done': 300, 'execs_per_sec': 30.5}, stats)

    def test_afl_grammarinator_stats_are_read_as_they_were_at_the_snapshot(self) -> None:
        # A snapshot may be collected long after its tick; fuzzer_stats is the state of the end.
        fuzzers_root = Path(__file__).resolve().parents[1] / 'fuzzers'
        with tempfile.TemporaryDirectory() as tmp:
            trial_root = Path(tmp)
            afl_out = trial_root / 'work' / 'default'
            afl_out.mkdir(parents=True)
            (afl_out / 'fuzzer_stats').write_text('execs_done : 9000\nexecs_per_sec : 50.00\n', encoding='utf-8')
            (afl_out / 'plot_data').write_text(
                '# relative_time, cycles_done, cur_item, corpus_count, pending_total, pending_favs, '
                'map_size, saved_crashes, saved_hangs, max_depth, execs_per_sec, total_execs, edges_found\n'
                '100, 0, 1, 10, 9, 1, 1.00%, 0, 0, 2, 20.00, 2000, 100\n'
                '200, 0, 2, 20, 18, 2, 2.00%, 0, 0, 3, 30.00, 6000, 200\n',
                encoding='utf-8',
            )

            stats = FuzzerLoader({'afl_grammarinator': fuzzers_root / 'afl_grammarinator'}).load(
                'afl_grammarinator'
            ).stats(trial_root, cutoff_elapsed_s=150)

        self.assertEqual({'execs_per_sec': 20.0, 'execs_done': 2000.0}, stats)

    def test_cross_fuzzer_imports_use_configured_root_namespace(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            fuzzers_root = Path(tmp) / 'external-fuzzer-root'
            base_run = fuzzers_root / 'base' / 'run'
            helper_run = fuzzers_root / 'helper' / 'run'
            base_run.mkdir(parents=True)
            helper_run.mkdir(parents=True)

            (base_run / 'fuzz.py').write_text(
                '''
from fuzzers.helper.run import fuzz as helper_fuzz


def get_stats(trial_root):
    return helper_fuzz.get_stats(trial_root)
'''.lstrip(),
                encoding='utf-8',
            )
            (helper_run / 'fuzz.py').write_text(
                '''
def get_stats(trial_root):
    return {'trial_root': str(trial_root)}
'''.lstrip(),
                encoding='utf-8',
            )

            stats = FuzzerLoader({'base': fuzzers_root / 'base'}).load('base').stats(Path('/trial'))

        self.assertEqual({'trial_root': '/trial'}, stats)


if __name__ == '__main__':
    unittest.main()
