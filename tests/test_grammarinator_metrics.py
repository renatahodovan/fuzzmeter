# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for the Grammarinator operation metrics.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path

from fuzzers.grammarinator.run import fuzz as grammarinator_fuzzer
from fuzzers.grammarinator.run.reporting import build_extra_sections
from fuzzmeter.reporting.plugin_api import ReportingContext
from tests.support.dbs import trial_report


class GrammarinatorMetricsTest(unittest.TestCase):
    '''Verify the operation counts and the chart made of the Grammarinator corpus names.'''

    def test_counts_the_operations_named_in_the_corpus(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            snapshot_dir = Path(tmp_dir) / 'snapshot'
            corpus_dir = snapshot_dir / 'corpus'
            corpus_dir.mkdir(parents=True)
            for name in (
                'id:000000,seed.js',
                'id:000001,id=0,src=-,op=generate',
                'id:000002,id=1,src=seed,op=replace_node',
                'id:000003,id=2,src=seed,op=replace_node',
            ):
                (corpus_dir / name).write_bytes(b'input')

            payload = grammarinator_fuzzer.get_custom_metrics(Path(tmp_dir) / 'trial', snapshot_dir=snapshot_dir)

        self.assertEqual({'counts': {'generate': 1, 'replace_node': 2}}, payload)

    def test_operation_ratio_chart(self) -> None:
        points = [
            {'elapsed_s': 60, 'stats': {'custom_metrics': {'counts': {'generate': 1, 'replace_node': 3}}}},
        ]
        ctx = ReportingContext(
            run_id='run',
            run_dir=Path('/tmp/run'),
            benchmark='bench',
            fuzz_target='target',
            fuzzer='grammarinator',
            trials=[trial_report()],
            timeseries_by_trial={1: {'trial_id': 1, 'points': points}},
            bugs=[],
            snapshot_dirs_by_trial={},
        )

        sections = build_extra_sections(ctx)

        self.assertEqual(['grammarinator-operations'], [section.id for section in sections])
        series = sections[0].charts[0].series
        self.assertEqual({'generate': 25.0, 'replace_node': 75.0}, {s.label: s.points[-1].y for s in series})


if __name__ == '__main__':
    unittest.main()
