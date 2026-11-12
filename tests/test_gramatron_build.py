# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Tests for the Gramatron build helpers.'''

from __future__ import annotations

import unittest

from fuzzers.gramatron.build.build import cull_dead_ends


class CullDeadEndsTest(unittest.TestCase):
    '''Verify that every dead end of a stack-limited automaton is culled.'''

    def test_dead_ends_are_culled_until_none_is_left(self) -> None:
        # 2 has no transitions; 4 only leads to 5, which has none either.
        automaton = {
            'init_state': '0',
            'final_state': '3',
            'numstates': 6,
            'pda': {
                '0': [['0_1', '1', 'a'], ['0_2', '2', 'b'], ['0_3', '4', 'c']],
                '1': [['1_1', '3', 'd']],
                '2': [],
                '4': [['4_1', '5', 'e']],
            },
        }
        cull_dead_ends(automaton)
        self.assertEqual(automaton['pda'], {'0': [['0_1', '1', 'a']], '1': [['1_1', '3', 'd']]})
        self.assertEqual(automaton['numstates'], 6)

    def test_no_walk_left_fails(self) -> None:
        automaton = {'init_state': '0', 'final_state': '3', 'numstates': 3, 'pda': {'0': [['0_1', '1', 'a']]}}
        with self.assertRaises(RuntimeError):
            cull_dead_ends(automaton)


if __name__ == '__main__':
    unittest.main()
