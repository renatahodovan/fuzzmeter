# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for reading the CPU topology of the host.'''

from __future__ import annotations

import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch

from fuzzmeter.run.cpus import physical_cores


class PhysicalCoresTest(unittest.TestCase):
    '''Verify that logical CPUs are grouped by the physical core they belong to.'''

    def test_hyperthreads_are_grouped_by_core_and_package(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            sys_cpu = Path(tmp_dir)
            # Two packages of two cores each, with the hyperthread siblings numbered after all cores.
            for cpu, (package, core) in enumerate([(0, 0), (0, 1), (1, 0), (1, 1)] * 2):
                topology = sys_cpu / f'cpu{cpu}' / 'topology'
                topology.mkdir(parents=True)
                (topology / 'physical_package_id').write_text(f'{package}\n', encoding='utf-8')
                (topology / 'core_id').write_text(f'{core}\n', encoding='utf-8')

            with patch('os.sched_getaffinity', return_value=set(range(8)), create=True):
                self.assertEqual([[0, 4], [1, 5], [2, 6], [3, 7]], physical_cores(sys_cpu))
            # Only the CPUs that the process may use count.
            with patch('os.sched_getaffinity', return_value={1, 3, 5}, create=True):
                self.assertEqual([[1, 5], [3]], physical_cores(sys_cpu))


if __name__ == '__main__':
    unittest.main()
