# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Write static report payloads and bundled web assets.'''

from __future__ import annotations

import json
import os
import csv

from pathlib import Path

from .assets import write_assets
from .payload import build_payload


def write_report(run_dir: Path, *, out_dir: Path) -> Path:
    '''Write a static web report directory for a resolved fuzzmeter run directory.'''

    run_dir = run_dir.resolve()
    out_dir = out_dir.resolve()
    payload = build_payload(run_dir, file_url_prefix=Path(os.path.relpath(run_dir, out_dir)).as_posix())
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / 'data.json').write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding='utf-8')
    mutator_rows = [
        row
        for target in payload.get('targets', [])
        for fuzzer in target.get('fuzzers', [])
        for section in fuzzer.get('extra_sections', [])
        for chart in section.get('charts', [])
        if chart.get('id') == 'mutator-interval-data'
        for row in chart.get('rows', [])
    ]
    if mutator_rows:
        old_columns = ('fuzzer', 'benchmark', 'fuzz_target', 'rep', 'snapshot', 'mutator', 'count')
        new_columns = (
            'fuzzer', 'benchmark', 'fuzz_target', 'rep', 'snapshot', 'elapsed_s', 'mutator',
            'entries', 'cov_entries', 'crashes', 'hangs', 'emitted', 'discarded',
            'new_entries_grafl', 'cov_entries_grafl', 'total_execs',
            'cov_rate', 'exec_share', 'yield', 'discard_rate',
        )
        for filename, columns in (('mutators.csv', old_columns), ('mutator_metrics.csv', new_columns)):
            with (out_dir / filename).open('w', newline='', encoding='utf-8') as handle:
                writer = csv.DictWriter(handle, fieldnames=columns, extrasaction='ignore')
                writer.writeheader()
                writer.writerows(
                    row for row in mutator_rows
                    if filename != 'mutators.csv' or int(row['count']) > 0
                )
    write_assets(out_dir, payload)
    return out_dir
