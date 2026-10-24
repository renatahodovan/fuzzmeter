'''Check GRAFL filename events and restart-aware process counter snapshots.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path

from fuzzers.afl_grammarinator.run import metrics


class GraflMetricsTest(unittest.TestCase):
    '''Exercise two AFL++ instances and a resumed counter stream.'''

    def test_names_and_interval_events(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            trial = Path(tmp)
            snapshot = trial / 'snapshots' / 'snap_000001'
            names = {
                'corpus/main': [
                    'id:000123,src:000045,time:1234,execs:89,replicate_quantified,+cov',
                    'id:000124,src:000045+000044,time:1235,execs:90,wrap_from_pool',
                    'id:000125,sync:secondary1,src:000045,time:1236,execs:91,wrap_from_pool,+cov',
                    'id:000000,time:0,execs:0,orig:s0',
                    'id:000126,src:000045,time:1237,execs:92,op:havoc,rep:4',
                ],
                'crashes/main': ['id:000007,sig:06,src:000045,time:1238,execs:93,wrap_from_pool'],
                'work/main/hangs': ['id:000003,src:000045,time:1239,execs:94,replicate_quantified'],
            }
            for directory, entries in names.items():
                root = (snapshot if not directory.startswith('work/') else trial) / directory
                root.mkdir(parents=True)
                for name in entries:
                    (root / name).write_bytes(b'x')

            result = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=2)

        self.assertEqual({'replicate_quantified': 1, 'wrap_from_pool': 1, 'op:havoc': 1}, result['counts'])
        self.assertEqual(1, result['events']['replicate_quantified']['cov_entries'])
        self.assertEqual(1, result['events']['wrap_from_pool']['crashes'])
        self.assertEqual({'replicate_quantified': 1}, result['hangs_total'])
        self.assertIsNone(result['grafl_stats'])
        self.assertEqual({'main': 3}, result['queue_by_instance'])

    def test_stats_align_to_snapshot_and_sum_instances_after_restart(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            trial = Path(tmp)
            snapshot = trial / 'snapshots' / 'snap_000001'
            (snapshot / 'corpus').mkdir(parents=True)
            rows = {
                'main': [
                    '1000,100,wrap,10,2,3,1',
                    '2000,200,wrap,20,3,5,2',
                    '3000,220,wrap,4,1,1,1',
                    '4000,300,wrap,9,2,3,2',
                ],
                'secondary1': ['1000,50,wrap,6,1,2,1', '3000,90,wrap,10,2,4,2'],
            }
            for instance, data in rows.items():
                root = trial / 'work' / instance
                root.mkdir(parents=True)
                (root / 'grafl_stats.csv').write_text(
                    'time,total_execs,mutator,emitted,discarded,new_entries,cov_entries\n'
                    + '\n'.join(data) + '\n', encoding='utf-8',
                )

            early = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=2)
            late = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=4)

        self.assertEqual(250, early['total_execs'])
        self.assertEqual(26, early['grafl_stats']['wrap']['emitted'])
        self.assertEqual(390, late['total_execs'])
        self.assertEqual(39, late['grafl_stats']['wrap']['emitted'])
        self.assertEqual(12, late['grafl_stats']['wrap']['new_entries'])
        self.assertEqual({'main': {'wrap': 8}, 'secondary1': {'wrap': 4}}, late['stats_by_instance'])

    def test_time_columns_follow_restarts_and_stay_none_in_old_csvs(self) -> None:
        old_header = 'time,total_execs,mutator,emitted,discarded,new_entries,cov_entries\n'
        new_header = 'time,total_execs,mutator,emitted,discarded,new_entries,cov_entries,time_ms,exec_ms\n'
        trials = {
            'new': {
                'main': new_header + '1000,100,wrap,10,2,3,1,40,60\n2000,200,wrap,20,3,5,2,90,110\n3000,220,wrap,4,1,1,1,5,7\n',
                'secondary1': new_header + '1000,50,wrap,6,1,2,1,30,20\n',
            },
            'old': {'main': old_header + '1000,100,wrap,10,2,3,1\n2000,200,wrap,20,3,5,2\n'},
            'mixed': {
                'main': new_header + '1000,100,wrap,10,2,3,1,40,60\n1000,100,pump,5,0,1,1,8,2\n',
                'secondary1': old_header + '1000,50,wrap,6,1,2,1\n',
            },
        }
        results = {}
        with tempfile.TemporaryDirectory() as tmp:
            for trial_name, instances in trials.items():
                trial = Path(tmp) / trial_name
                snapshot = trial / 'snapshots' / 'snap_000001'
                (snapshot / 'corpus').mkdir(parents=True)
                for instance, text in instances.items():
                    root = trial / 'work' / instance
                    root.mkdir(parents=True)
                    (root / 'grafl_stats.csv').write_text(text, encoding='utf-8')
                results[trial_name] = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=3)['grafl_stats']

        # main restarts after 2 s, so its counters continue from 90 and 110; secondary1 adds its own.
        self.assertEqual({'emitted': 30, 'discarded': 5, 'new_entries': 8, 'cov_entries': 4, 'time_ms': 125, 'exec_ms': 137}, results['new']['wrap'])
        self.assertEqual({'emitted': 20, 'discarded': 3, 'new_entries': 5, 'cov_entries': 2, 'time_ms': None, 'exec_ms': None}, results['old']['wrap'])
        # An instance without the columns leaves the summed time of its mutators unknown, not partial.
        self.assertEqual((16, None, None), (results['mixed']['wrap']['emitted'], results['mixed']['wrap']['time_ms'], results['mixed']['wrap']['exec_ms']))
        self.assertEqual((8, 2), (results['mixed']['pump']['time_ms'], results['mixed']['pump']['exec_ms']))

    def test_raw_afl_files_survive_decoder_losses_and_follow_logical_time(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            trial = Path(tmp)
            snapshot = trial / 'snapshots' / 'snap_000001'
            (snapshot / 'corpus').mkdir(parents=True)
            files = {
                'main/queue': [
                    'id:000001,src:000000,time:1000,execs:10,wrap,+cov',
                    'id:000002,src:000000,time:3000,execs:20,wrap',
                    'id:000003,sync:secondary1,src:000000,time:1000,execs:10,wrap,+cov',
                ],
                'secondary1/queue': ['id:000001,src:000000,time:1000,execs:10,pump,+cov'],
                'main/crashes': ['id:000001,sig:06,src:000000,time:2000,execs:12,wrap'],
            }
            for directory, names in files.items():
                root = trial / 'work' / directory
                root.mkdir(parents=True)
                for name in names:
                    (root / name).write_bytes(b'x')

            early = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=2)
            late = metrics.get_custom_metrics(trial, snapshot_dir=snapshot, cutoff_elapsed_s=3)

        self.assertEqual(1, early['raw_events_total']['wrap']['entries'])
        self.assertEqual(1, early['raw_events_total']['wrap']['cov_entries'])
        self.assertEqual(1, early['raw_events_total']['wrap']['crashes'])
        self.assertEqual(2, late['raw_events_total']['wrap']['entries'])
        self.assertEqual({'main': 2, 'secondary1': 1}, late['raw_queue_by_instance_total'])


if __name__ == '__main__':
    unittest.main()
