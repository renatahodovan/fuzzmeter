# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for the memory budget that admits measurement jobs.'''

from __future__ import annotations

import tempfile
import threading
import time
import unittest

from pathlib import Path

from fuzzmeter.repro.memory_budget import MemoryBudget

GIB = 1024 ** 3


class MemoryBudgetTest(unittest.TestCase):
    '''Verify how many jobs the budget lets run side by side.'''

    def _max_concurrency(self, budget: MemoryBudget, keys: list[tuple[str, str]]) -> int:
        running = 0
        peak = 0
        lock = threading.Lock()

        def job(key: tuple[str, str]) -> None:
            nonlocal running, peak
            with budget.admit(key):
                with lock:
                    running += 1
                    peak = max(peak, running)
                time.sleep(0.2)
                with lock:
                    running -= 1

        threads = [threading.Thread(target=job, args=(key,)) for key in keys]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join(10)
        self.assertFalse(any(thread.is_alive() for thread in threads))
        return peak

    def _budget(self, root: Path, *, total_gib: int, available_gib: int) -> MemoryBudget:
        meminfo = root / 'meminfo'
        meminfo.write_text(
            f'MemTotal:       {total_gib * 1024 * 1024} kB\n'
            f'MemFree:        1 kB\n'
            f'MemAvailable:   {available_gib * 1024 * 1024} kB\n',
            encoding='utf-8',
        )
        return MemoryBudget(meminfo)

    def test_jobs_without_a_measured_peak_run_alone(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            budget = self._budget(Path(tmp_dir), total_gib=100, available_gib=90)
            self.assertEqual(1, self._max_concurrency(budget, [('merge', 'image')] * 3))

    def test_measured_jobs_run_side_by_side_while_memory_covers_their_peaks(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            # 50 GiB available, 10 GiB reserve: three jobs of 8 GiB with headroom (12 GiB) fit.
            budget = self._budget(Path(tmp_dir), total_gib=100, available_gib=50)
            budget.record(('merge', 'image'), 8 * GIB)
            self.assertEqual(3, self._max_concurrency(budget, [('merge', 'image')] * 5))

    def test_job_of_an_unmeasured_kind_waits_for_the_running_ones(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            budget = self._budget(Path(tmp_dir), total_gib=100, available_gib=90)
            budget.record(('batch', 'image'), GIB)
            keys = [('batch', 'image'), ('batch', 'image'), ('merge', 'image'), ('batch', 'image')]
            order: list[tuple[str, int]] = []
            lock = threading.Lock()

            def job(index: int, key: tuple[str, str]) -> None:
                time.sleep(0.05 * index)
                with budget.admit(key):
                    with lock:
                        order.append(('start', index))
                    time.sleep(0.2)
                    with lock:
                        order.append(('end', index))

            threads = [threading.Thread(target=job, args=(index, key)) for index, key in enumerate(keys)]
            for thread in threads:
                thread.start()
            for thread in threads:
                thread.join(10)

        # The unmeasured merge starts only after both batches ended, and the batch queued
        # behind it does not overtake it.
        self.assertLess(order.index(('end', 1)), order.index(('start', 2)))
        self.assertLess(order.index(('end', 0)), order.index(('start', 2)))
        self.assertLess(order.index(('end', 2)), order.index(('start', 3)))

    def test_without_meminfo_jobs_run_one_at_a_time(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            budget = MemoryBudget(Path(tmp_dir) / 'missing')
            budget.record(('merge', 'image'), GIB)
            self.assertEqual(1, self._max_concurrency(budget, [('merge', 'image')] * 3))


if __name__ == '__main__':
    unittest.main()
