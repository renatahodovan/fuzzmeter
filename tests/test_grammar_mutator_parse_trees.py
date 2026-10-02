# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for parsing seeds into trees as Grammar-Mutator parses them.'''

from __future__ import annotations

import importlib
import shutil
import tempfile
import unittest
import zipfile

from pathlib import Path
from unittest import mock

from fuzzers.bnf import seed_trees
from fuzzers.bnf.seed_trees import NoTree, Seed
from fuzzers.grammar_mutator.build.parse_trees import GrammarMutatorTrees

# The shape of the ANTLR grammars that Grammar-Mutator translates its grammars into: the entry
# rule (rule 0) lists the keys that no other key refers to, and the keys follow (rule 1 on).
GRAMMAR = r'''grammar Grammar;
entry
    : node_START EOF
    | node_OTHER EOF
    ;
node_START
    : node_LIST '\n'
    ;
node_LIST
    : '[]'
    | '[' node_ITEMS ']'
    ;
node_ITEMS
    : node_ITEM
    | node_ITEM ',' node_ITEMS
    ;
node_ITEM
    : '1'
    | node_LIST
    ;
node_OTHER
    : '2'
    ;
'''

START, LIST, ITEMS, ITEM = 1, 2, 3, 4
NONE = 0xffffffff


def node(node_type: int, alternative: int, *subnodes: bytes, value: bytes = b'') -> bytes:
    header = (node_type, alternative, len(subnodes), len(value))
    return b''.join(n.to_bytes(4, 'little') for n in header) + value + b''.join(subnodes)


def terminal(value: bytes) -> bytes:
    return node(0, 0, value=value)


class FailingDerivations:
    '''Derivations of a converted grammar that no seed has.'''

    def key(self) -> bytes:
        return b'failing'

    def load(self, work_dir: Path) -> None:
        pass

    def tree(self, path: Path) -> Seed:
        raise NoTree('syntax error')


@unittest.skipUnless(shutil.which('java') and Path(seed_trees.ANTLR_JAR).is_file(), 'needs Java and the ANTLR tool')
class GrammarMutatorTreesTest(unittest.TestCase):
    '''Verify that the trees are those that the ANTLR shim of Grammar-Mutator makes.'''

    @classmethod
    def setUpClass(cls) -> None:
        cls.tmp = tempfile.TemporaryDirectory()
        root = Path(cls.tmp.name)
        (root / 'Grammar.g4').write_text(GRAMMAR, encoding='utf-8')
        cls.g4 = root / 'Grammar.g4'
        cls.trees = GrammarMutatorTrees(cls.g4)
        (root / 'work').mkdir()
        cls.trees.load(root / 'work')

    @classmethod
    def tearDownClass(cls) -> None:
        cls.tmp.cleanup()

    def test_rule_nodes_have_rule_indices_and_alternatives(self) -> None:
        self.assertEqual(self.trees.parse(b'[1,[]]\n'), (node(
            START, 0,
            node(LIST, 1,
                 terminal(b'['),
                 node(ITEMS, 1,
                      node(ITEM, 0, terminal(b'1')),
                      terminal(b','),
                      node(ITEMS, 0, node(ITEM, 1, node(LIST, 0, terminal(b'[]'))))),
                 terminal(b']')),
            terminal(b'\n'),
        ), 'parsed'))

    def test_missing_tokens_are_error_nodes_with_resolved_escapes(self) -> None:
        # The C++ runtime quotes the literal with the escape resolved, a newline here.
        self.assertEqual(self.trees.parse(b'[1]'), (node(
            START, 0,
            node(LIST, 1, terminal(b'['), node(ITEMS, 0, node(ITEM, 0, terminal(b'1'))), terminal(b']')),
            terminal(b"<missing '\n'>"),
        ), 'parsed'))

    def test_seeds_that_match_no_start_key_keep_their_tokens_under_the_first_key(self) -> None:
        # The lexer drops the x, the entry rule predicts no alternative and skips the rest.
        self.assertEqual(self.trees.parse(b'x1\n'), (
            node(START, NONE, terminal(b'1'), terminal(b'\n')), 'unparsed'))

    def test_unreadable_seeds_are_single_error_nodes_under_the_first_key(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'seed'
            path.write_bytes(b'[\xff]\n')
            self.assertEqual(self.trees.tree(path), Seed(
                b'[\xff]\n', node(START, NONE, terminal(b'[\xff]\n')), 'unread', 'not UTF-8'))

    def test_build_keeps_every_seed_with_a_tree(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            out = root / 'out'
            out.mkdir()
            with zipfile.ZipFile(out / 'target_seed_corpus.zip', 'w') as zf:
                zf.writestr('good', '[1]\n')
                zf.writestr('bad', '2]\n')
            trees = GrammarMutatorTrees(self.g4, FailingDerivations())  # type: ignore[arg-type]
            dest = root / 'dest' / 'target'
            # The workers of the build pickle its functions by name, and the fuzzer loader tests may
            # have imported the fuzzers package anew since this module imported it.
            build = importlib.import_module('fuzzers.bnf.seed_trees').build
            with mock.patch.dict('os.environ', {'FM_FUZZER_BUILD_CACHE_DIR': str(root / 'cache')}):
                build(out_dir=out, dest=root / 'dest', seed_trees=trees)
            self.assertEqual(sorted(path.name for path in (dest / 'seeds').iterdir()), ['bad', 'good'])
            self.assertEqual((dest / 'seeds' / 'bad').read_bytes(), b'2]\n')
            self.assertEqual((dest / 'trees' / 'good').read_bytes(), self.trees.parse(b'[1]\n')[0])
            self.assertEqual((dest / 'trees' / 'bad').read_bytes(), self.trees.parse(b'2]\n')[0])
