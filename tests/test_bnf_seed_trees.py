# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for turning seeds into derivations of converted grammars.'''

from __future__ import annotations

import shutil
import tempfile
import unittest
import zipfile

from pathlib import Path
from unittest import mock

from fuzzers.bnf import convert, seed_trees
from fuzzers.bnf.convert import Nt
from fuzzers.bnf.seed_trees import Converter, NoDerivation, Rule, Token

RULES = {
    'start': [[Nt('program')]],
    'program': [[Nt('program__h0')]],
    'program__h0': [[], [Nt('statement'), Nt('program__h0')]],
    'statement': [[Nt('Var'), ' ', Nt('Identifier'), ' ', Nt('eos')], [Nt('getter')]],
    'getter': [['get', ' ', Nt('Identifier'), ' ']],
    'eos': [[Nt('SemiColon'), ' ']],
    'Var': [['var']],
    'SemiColon': [[';']],
    'Identifier': [['x'], ['y']],
}

LIST_GRAMMAR = '''
grammar List;
document : list EOF ;
list : '[' (item (',' item)*)? ']' ;
item : NUMBER | list ;
NUMBER : [0-9]+ ;
WS : [ \\t\\n]+ -> channel(HIDDEN) ;
COMMENT : '#' ~[\\n]* -> channel(HIDDEN) ;
'''


class SeedTreesTest(unittest.TestCase):
    '''Verify the matching of parse trees against converted grammars.'''

    def test_tokens_rules_and_separators_match(self) -> None:
        '''Verify that a parse tree becomes the derivation whose text is the canonical seed.'''
        tree = Rule('program', [Rule('statement', [Token('Var', 'var'), Token('Identifier', 'y', '  '),
                                                   Rule('eos', [Token('SemiColon', ';', '\n')])])])
        derivation = Converter(RULES, {'Identifier'}, ' ').convert(tree)
        self.assertEqual(seed_trees.text(derivation), 'var y  ;\n')
        statement = derivation[2][0][2][0][2][0]
        self.assertEqual(statement[:2], ('statement', 0))
        self.assertEqual(statement[2][2], ('Identifier', 1, ['y']))

    def test_unlisted_text_of_open_token_is_a_leaf(self) -> None:
        '''Verify that a token text missing from its token rule becomes a leaf of the token rule.'''
        tree = Rule('statement', [Token('Var', 'var'), Token('Identifier', 'zz'), Rule('eos', [Token('SemiColon', ';')])])
        derivation = Converter(RULES, {'Identifier'}, ' ').convert(Rule('program', [tree]))
        self.assertIn(('Identifier', None, ['zz']), derivation[2][0][2][0][2][0][2])
        with self.assertRaises(NoDerivation):
            Converter(RULES, set(), ' ').convert(Rule('program', [tree]))

    def test_literal_matches_single_token_subtree(self) -> None:
        '''Verify that a literal of the grammar matches a subtree of one token with its text.'''
        tree = Rule('statement', [Rule('getter', [Rule('identifier', [Token('Identifier', 'get')]), Token('Identifier', 'x')])])
        derivation = Converter(RULES, {'Identifier'}, ' ').convert(Rule('program', [tree]))
        self.assertEqual(seed_trees.text(derivation), 'get x ')

    def test_empty_rule_gets_shortest_derivation(self) -> None:
        '''Verify that an empty node that the grammar cannot derive empty is repaired.'''
        tree = Rule('statement', [Token('Var', 'var'), Token('Identifier', 'x'), Rule('eos', [])])
        converter = Converter(RULES, {'Identifier'}, ' ')
        derivation = converter.convert(Rule('program', [tree]))
        self.assertEqual(seed_trees.text(derivation), 'var x ; ')
        self.assertEqual(converter.repairs, 1)

    def test_newline_separator_matches_like_a_space(self) -> None:
        '''Verify that a whitespace terminal other than the separator keeps the whitespace of the seed.'''
        rules = {'start': [[Nt('list')]], 'list': [[Nt('Identifier'), '\n', Nt('Identifier')]], 'Identifier': [['x'], ['y']]}
        tree = Rule('start', [Rule('list', [Token('Identifier', 'x', '  '), Token('Identifier', 'y')])])
        self.assertEqual(seed_trees.text(Converter(rules, set(), ' ').convert(tree)), 'x  y')

    def test_glued_copy_matches_the_nodes_of_its_rule(self) -> None:
        '''Verify that the copy of a rule without its leading space matches the parse tree nodes of the rule.'''
        rules = {
            'start': [[Nt('list')]],
            'list': [[' ', Nt('Open'), Nt('item__glued'), ' ', Nt('Close')], [' ', Nt('Open'), Nt('Close')]],
            'item': [[' ', Nt('Number')], [Nt('list')]],
            'item__glued': [[Nt('Number')], [Nt('list__glued')]],
            'list__glued': [[Nt('Open'), Nt('item__glued'), ' ', Nt('Close')], [Nt('Open'), Nt('Close')]],
            'Open': [['[']],
            'Close': [[']']],
            'Number': [['1']],
        }
        inner = Rule('list', [Token('Open', '['), Token('Close', ']')])
        tree = Rule('list', [Token('Open', '['), Rule('item', [inner]), Token('Close', ']')])
        derivation = Converter(rules, set(), ' ').convert(tree)
        self.assertEqual(seed_trees.text(derivation), ' [[] ]')
        self.assertEqual(derivation[2][0][2][2][:2], ('item__glued', 1))
        self.assertEqual(derivation[2][0][2][2][2][0][:2], ('list__glued', 1))

    def test_glued_copy_of_a_pruned_rule_matches_its_nodes(self) -> None:
        '''Verify that a rule node matches the copy of its rule when only the copy is left in the grammar.'''
        rules = {
            'start': [[Nt('list')]],
            'list': [[' ', Nt('Open'), Nt('item__glued'), ' ', Nt('Close')]],
            'item__glued': [[Nt('Number')]],
            'Open': [['[']],
            'Close': [[']']],
            'Number': [['1']],
        }
        tree = Rule('list', [Token('Open', '['), Rule('item', [Token('Number', '1')]), Token('Close', ']')])
        derivation = Converter(rules, set(), ' ').convert(tree)
        self.assertEqual(seed_trees.text(derivation), ' [1 ]')

    def test_mismatching_children_have_no_derivation(self) -> None:
        '''Verify that a rule node whose children the grammar cannot derive is an error.'''
        tree = Rule('statement', [Token('Var', 'var'), Rule('eos', [Token('SemiColon', ';')])])
        with self.assertRaises(NoDerivation):
            Converter(RULES, {'Identifier'}, ' ').convert(Rule('program', [tree]))

    def test_grammar_mutator_trees(self) -> None:
        '''Verify node types, cost-ordered rule ids, terminals and token leaves of Grammar-Mutator trees.'''
        rules = {'start': [[Nt('Identifier'), ' ', Nt('Identifier')]], 'Identifier': [['abc'], ['x']]}

        def node(node_type: int, rule_id: int, subnodes: int, value: bytes = b'') -> bytes:
            return b''.join(n.to_bytes(4, 'little') for n in (node_type, rule_id, subnodes, len(value))) + value

        derivation = ('start', 0, [('Identifier', 0, ['abc']), '\n', ('Identifier', None, ['zz'])])
        self.assertEqual(seed_trees.grammar_mutator_writer(rules)(derivation), b''.join([
            node(1, 0, 3),
            node(2, 1, 1), node(0, 0, 0, b'abc'),  # 'abc' costs more than 'x', so it is the second
            node(0, 0, 0, b'\n'),  # the separator keeps the whitespace of the seed
            node(2, 2, 0, b'zz'),  # the leaf of a token gets the number of its alternatives
        ]))

    def test_nautilus_trees(self) -> None:
        '''Verify the rule numbers, token leaves, sizes and parents of postcard serialized Nautilus inputs.'''
        rules = {'start': [[Nt('ID'), ' ', Nt('ID')]], 'ID': [['a'], ['b']]}
        # R_start is rule 0, R_ID 1 and 2, START 3 and the regular expression of ID 4.
        derivation = ('start', 0, [('ID', 1, ['b']), '\n', ('ID', None, ['zz'])])
        self.assertEqual(seed_trees.nautilus_writer(rules, {'ID'})(derivation), bytes([
            4, 0, 3, 0, 0, 0, 2, 1, 4, 2, *b'zz',  # START, R_start, the second R_ID, the leaf of ID
            4, 4, 3, 1, 1,  # the sizes of the subtrees
            4, 0, 0, 1, 1,  # the parents
        ]))

    def test_grammar_mutator_text(self) -> None:
        '''Verify that the text of a Grammar-Mutator tree is that of its derivation, without the values of inner nodes.'''
        rules = {'start': [[Nt('Identifier'), ' ', Nt('Identifier')]], 'Identifier': [['abc'], ['x']]}
        derivation = ('start', 0, [('Identifier', 0, ['abc']), '\n', ('Identifier', None, ['zz'])])
        tree = seed_trees.grammar_mutator_writer(rules)(derivation)
        self.assertEqual(seed_trees.grammar_mutator_text(tree), b'abc\nzz')
        # tree_to_buf writes the values of the nodes without subnodes only.
        inner = b''.join([
            *(n.to_bytes(4, 'little') for n in (1, 0, 1, 2)), b'no',
            *(n.to_bytes(4, 'little') for n in (0, 0, 0, 3)), b'abc',
        ])
        self.assertEqual(seed_trees.grammar_mutator_text(inner), b'abc')

    def test_nautilus_text(self) -> None:
        '''Verify that Nautilus inputs unparse to the formats of their rules, with escaped braces and token leaves.'''
        rules = {'start': [[Nt('ID'), ' { ', Nt('ID'), '\\'], [Nt('ID')]], 'ID': [['a'], ['b']]}
        derivation = ('start', 0, [('ID', 1, ['b']), ' { ', ('ID', None, ['zz']), '\\'])
        tree = seed_trees.nautilus_writer(rules, {'ID'})(derivation)
        self.assertEqual(seed_trees.nautilus_text(rules, {'ID'})(tree), b'b { zz\\')

    @unittest.skipUnless(shutil.which('java') and Path(seed_trees.ANTLR_JAR).is_file(), 'needs Java and the ANTLR tool')
    def test_build_writes_canonical_seeds_and_trees(self) -> None:
        '''Verify that the seeds of a corpus archive are parsed, converted and written.'''
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            grammar = root / 'List.g4'
            grammar.write_text(LIST_GRAMMAR, encoding='utf-8')
            raw = convert.from_antlr([str(grammar)], 'document')
            rules = convert.tokenize(raw, 3)
            out = root / 'out'
            out.mkdir()
            with zipfile.ZipFile(out / 'target_seed_corpus.zip', 'w') as zf:
                zf.writestr('a', '[1, [22]]  # nested\n')
                zf.writestr('dir/b', '[]')
                zf.writestr('c', '[1,')
            def build() -> None:
                seed_trees.build(out_dir=out, dest=root / 'dest', seed_trees=seed_trees.Derivations(
                    parser_grammars=[str(grammar)], rule='document', rules=rules, open_tokens=convert.open_tokens(raw),
                    separator=' ', write_tree=lambda derivation: repr(derivation).encode()))

            seeds = root / 'dest' / 'target' / 'seeds'
            with mock.patch.dict('os.environ', {'FM_FUZZER_BUILD_CACHE_DIR': str(root / 'cache')}):
                build()
                self.assertEqual(sorted(path.name for path in seeds.iterdir()), ['a', 'dir_b'])
                self.assertEqual((seeds / 'a').read_text(), '[ 1 , [ 22 ] ]   \n')
                self.assertEqual((seeds / 'dir_b').read_text(), '[ ] ')
                self.assertTrue((root / 'dest' / 'target' / 'trees' / 'a').read_bytes().startswith(b"('start', 0,"))
                # The second build of the same seeds reuses the trees of the first.
                with mock.patch.object(seed_trees, 'load_parser', side_effect=AssertionError('parsed again')):
                    build()
                self.assertEqual(sorted(path.name for path in seeds.iterdir()), ['a', 'dir_b'])
                self.assertEqual((seeds / 'a').read_text(), '[ 1 , [ 22 ] ]   \n')
