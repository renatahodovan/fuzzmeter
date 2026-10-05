# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Render the share of the Grammarinator operations in the corpus as the AFL plugin does for mutators.'''

from __future__ import annotations

from typing import Any

from fuzzers.afl.run.reporting import mutator_report
from fuzzmeter.reporting.plugin_api import ChartSpec, ExtraSection, ReportingContext


def build_extra_sections(ctx: ReportingContext) -> list[ExtraSection]:
    '''Build the chart of the operations that made the inputs, from the custom metrics of the snapshots.'''

    series, _ = mutator_report(ctx)
    if not series:
        return []
    return [
        ExtraSection(
            id='grammarinator-operations',
            title='Grammarinator operations',
            charts=[
                ChartSpec(
                    id='operation-ratio',
                    type='stacked_area',
                    title='Operation ratio',
                    subtitle='Percentage distribution of the generation, mutators and recombiners of Grammarinator '
                             'across snapshot corpora. On a libFuzzer target, the corpus keeps the inputs that covered '
                             'new features; on any other target, it keeps every input, so the share is of the inputs '
                             'made, not of the useful ones.',
                    x_mode='time',
                    y_mode='percent',
                    series=series,
                )
            ],
        )
    ]


def build_debug_info(ctx: ReportingContext) -> dict[str, Any]:
    '''Describe the bucketing of the operation chart and its rendered series count.'''

    return mutator_report(ctx)[1]
