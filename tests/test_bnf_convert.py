# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Regression tests for the ANTLR to BNF grammar converter.'''

from __future__ import annotations

import importlib.util
import json
import tempfile
import unittest

from pathlib import Path

from fuzzers.bnf import convert
from fuzzers.bnf.convert import Nt

LIST_GRAMMAR = '''
grammar List;
list : '[' (item (',' item)*)? ']' EOF ;
item : NUMBER | list ;
NUMBER : [0-9]+ ;
WS : [ \\t]+ -> skip ;
'''


class BnfConvertTest(unittest.TestCase):
    '''Verify the BNF model and the per-fuzzer emitters.'''

    def test_prune_removes_unproductive_and_unreachable_rules(self) -> None:
        '''Verify that alternatives using a rule without finite derivation disappear with the rule.'''
        rules = {
            'start': [[Nt('a')], [Nt('loop')]],
            'a': [['x']],
            'loop': [[Nt('loop'), 'y']],
            'orphan': [['z']],
        }
        self.assertEqual(convert.prune(rules), {'start': [[Nt('a')]], 'a': [['x']]})

    def test_prune_rejects_unproductive_start(self) -> None:
        '''Verify that a grammar whose start derives nothing finite is an error.'''
        with self.assertRaises(ValueError):
            convert.prune({'start': [[Nt('start')]]})

    def test_tokenize_replaces_tokens_by_samples_deterministically(self) -> None:
        '''Verify that tokens become terminal alternatives while parser rules keep their shape.'''
        rules = {
            'start': [[Nt('NUM'), ' ', Nt('NUM')]],
            'NUM': [[Nt('cs__0'), Nt('NUM__h0')]],
            'NUM__h0': [[], [Nt('cs__0'), Nt('NUM__h0')]],
            'cs__0': [['0'], ['1']],
        }
        tokenized = convert.tokenize(rules, 3)
        self.assertEqual(list(tokenized), ['start', 'NUM'])
        self.assertEqual(tokenized['start'], rules['start'])
        self.assertEqual(len(tokenized['NUM']), 3)
        self.assertIn(['0'], tokenized['NUM'])
        self.assertEqual(tokenized, convert.tokenize(rules, 3))

    def test_tokenize_keeps_the_literals_of_tokens(self) -> None:
        '''Verify that a token keeps its literal alternatives and gets samples only for the others.'''
        rules = {
            'start': [[Nt('ID'), ' ', Nt('KW')]],
            'ID': [['Array'], ['Ma', 'th'], [Nt('cs__0'), Nt('ID__h0')]],
            'ID__h0': [[], [Nt('cs__0'), Nt('ID__h0')]],
            'KW': [['var'], ['let']],
            'cs__0': [['a'], ['b']],
        }
        tokenized = convert.tokenize(rules, 2)
        self.assertEqual(tokenized['ID'][:2], [['Array'], ['Math']])
        self.assertEqual(len(tokenized['ID']), 4)
        self.assertIn(['a'], tokenized['ID'])
        self.assertEqual(tokenized['KW'], [['var'], ['let']])

    def test_tokenize_case_insensitive_keyword_without_exhausting_sample_budget(self) -> None:
        '''A case-insensitive keyword needs only two forms, not 100 sampled variants.'''
        rules = {
            'start': [[Nt('Echo')]],
            'Echo': [[Nt('cs__0'), Nt('cs__1'), Nt('cs__2'), Nt('cs__3')]],
            'cs__0': [['E'], ['e']],
            'cs__1': [['C'], ['c']],
            'cs__2': [['H'], ['h']],
            'cs__3': [['O'], ['o']],
        }
        self.assertEqual(convert.tokenize(rules, 100)['Echo'], [['ECHO'], ['echo']])
        self.assertEqual(convert.tokenize(rules, 1)['Echo'], [['echo']])
        self.assertIn('Echo', convert.open_tokens(rules))

    def test_fuzzingbook_spells_out_terminals_that_look_like_keys(self) -> None:
        '''Verify that a terminal equal to a key is not mistaken for a nonterminal.'''
        grammar = convert.to_fuzzingbook({'start': [['<a>', Nt('a')]], 'a': [['x'], []]})
        self.assertEqual(grammar, {'<start>': [['<', 'a', '>', '<a>']], '<a>': [['x'], []]})

    def test_grammar_mutator_names_differ_beyond_case(self) -> None:
        '''Verify that nonterminals differing only in case get distinct names and terminals stay text.'''
        grammar = convert.to_grammar_mutator({'start': [[Nt('id'), Nt('Id')]], 'id': [['\ufeff']], 'Id': [['x']]})
        self.assertEqual(grammar, {'<start>': [['<id>', '<Id_>']], '<id>': [['\ufeff']], '<Id_>': [['x']]})

    def test_nautilus_escapes_braces_and_isolates_trailing_backslashes(self) -> None:
        '''Verify that braces are escaped and a backslash never runs into a nonterminal reference.'''
        rules = {'start': [['{', Nt('a'), '}'], ['\\', Nt('a')]], 'a': [['x']]}
        self.assertEqual(convert.to_nautilus(rules), [
            ['R_start', '\\{{R_a}\\}'],
            ['R_start', '{L_0}{R_a}'],
            ['R_a', 'x'],
            ['L_0', '\\'],
        ])

    def test_nautilus_python_adds_start_and_regex_carriers(self) -> None:
        '''Verify that the Python grammar follows the JSON rules with START and the regular expressions of open tokens.'''
        rules = {'start': [[Nt('ID'), ' ']], 'ID': [['a.b'], ['x']]}
        self.assertEqual(convert.to_nautilus_python(rules, {'ID', 'Other'}).splitlines(), [
            "ctx.rule('R_start', '{R_ID} ')",
            "ctx.rule('R_ID', 'a.b')",
            "ctx.rule('R_ID', 'x')",
            "ctx.rule('START', '{R_start}')",
            "ctx.regex('R_ID', 'a\\\\.b|x')",
        ])

    def test_gramatron_grammar_is_epsilon_free_and_quotes_are_escaped(self) -> None:
        '''Verify epsilon elimination and the stand-ins for characters Gramatron cannot read.'''
        rules = {'start': [["'", Nt('opt'), '\n']], 'opt': [[], ['x', Nt('opt')]]}
        self.assertEqual(convert.to_gramatron(rules), {
            'n_start': ["'\x01' n_opt '\x02'", "'\x01\x02'"],
            'n_opt': ["'x' n_opt", "'x'"],
        })

    def test_gramatron_grammar_is_right_recursive(self) -> None:
        '''Verify that direct left recursion becomes right recursion without empty alternatives.'''
        rules = {'start': [[Nt('e')]], 'e': [[Nt('e'), Nt('op'), Nt('n')], [Nt('n')]], 'op': [['+'], ['-']], 'n': [['1'], ['2']]}
        self.assertEqual(convert.to_gramatron(rules), {
            'n_start': ['n_e'],
            'n_e': ['n_n', 'n_n n_e__tail'],
            'n_op': ["'+'", "'-'"],
            'n_n': ["'1'", "'2'"],
            'n_e__tail': ['n_op n_n', 'n_op n_n n_e__tail'],
        })

    def test_gramatron_rejects_indirect_left_recursion(self) -> None:
        '''Verify that indirect left recursion, which Gramatron's GNF converter cannot handle, is reported.'''
        rules = {'start': [[Nt('a')]], 'a': [[Nt('b'), 'x'], ['y']], 'b': [[Nt('a'), 'z']]}
        with self.assertRaisesRegex(ValueError, 'indirectly left-recursive'):
            convert.to_gramatron(rules)

    def test_gramatron_fuses_runs_of_terminals_and_tokens(self) -> None:
        '''Verify that a run of terminals and tokens becomes one symbol, with at most one token of several alternatives.'''
        rules = {
            'start': [[Nt('k'), ' ', Nt('n'), ' ', Nt('lp'), ' ', Nt('start')], [Nt('n')]],
            'k': [['if'], ['do']], 'n': [['1'], ['2']], 'lp': [['(']],
        }
        self.assertEqual(convert.to_gramatron(rules), {
            'n_start': ['n_k__fused0 n_n__fused1 n_start', 'n_n'],
            'n_n': ["'1'", "'2'"],
            'n_k__fused0': ["'if '", "'do '"],
            'n_n__fused1': ["'1 ( '", "'2 ( '"],
        })

    def test_restore_gramatron_escapes_in_automaton(self) -> None:
        '''Verify that the stand-ins are turned back in every string of the automaton.'''
        with tempfile.TemporaryDirectory() as root:
            automaton = Path(root) / 'automaton.json'
            automaton.write_text(json.dumps({'pda': [{'terminal': '\x01a\x02'}]}), encoding='utf-8')
            convert.restore_gramatron_escapes(automaton)
            self.assertEqual(json.loads(automaton.read_text(encoding='utf-8')), {'pda': [{'terminal': "'a\n"}]})

    def test_antlr_escapes_literals(self) -> None:
        '''Verify the combined grammar with its start rule and escaped literals.'''
        grammar = convert.to_antlr({'start': [[Nt('a')]], 'a': [["'\\\n\u00e9\U00010000"], []]}, 'Conv')
        self.assertIn('start : r_start ;', grammar)
        self.assertIn("r_a\n    : '\\'\\\\\\n\\u00E9\U00010000'\n    | \n    ;", grammar)

    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_from_antlr_builds_space_separated_bnf(self) -> None:
        '''Verify the BNF built from an ANTLR grammar: helpers, charsets, separators, no EOF and no skipped tokens.'''
        with tempfile.TemporaryDirectory() as root:
            grammar = Path(root) / 'List.g4'
            grammar.write_text(LIST_GRAMMAR, encoding='utf-8')
            rules = convert.from_antlr([str(grammar)], 'list')

        self.assertEqual(next(iter(rules)), 'start')
        self.assertEqual(rules['start'], [[Nt('list')]])
        self.assertEqual(rules['list'], [[Nt('T__0'), ' ', Nt('list__h1'), Nt('T__2'), ' ']])
        self.assertEqual(rules['list__h1'], [[], [Nt('item'), Nt('list__h0')]])
        self.assertEqual(rules['list__h0'], [[], [Nt('T__1'), ' ', Nt('item'), Nt('list__h0')]])
        self.assertEqual(rules['item'], [[Nt('NUMBER'), ' '], [Nt('list')]])
        self.assertEqual(rules['NUMBER'], [[Nt('cs__1'), Nt('NUMBER__h0')]])
        self.assertEqual(rules['cs__1'], [[str(d)] for d in range(10)])
        self.assertNotIn('WS', rules)

    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_from_antlr_leaves_the_spacing_to_the_grammar_on_request(self) -> None:
        '''Verify that the tokens of parser rules can be left unseparated.'''
        with tempfile.TemporaryDirectory() as root:
            grammar = Path(root) / 'List.g4'
            grammar.write_text(LIST_GRAMMAR, encoding='utf-8')
            rules = convert.from_antlr([str(grammar)], 'list', spaces=False)

        self.assertEqual(rules['item'], [[Nt('NUMBER')], [Nt('list')]])
        self.assertNotIn(' ', [symbol for alternatives in rules.values() for alternative in alternatives for symbol in alternative])

    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_from_antlr_puts_a_space_before_the_tokens_but_the_tight_ones(self) -> None:
        '''Verify that the tokens can be named by their text or by their rule to leave them without a space before.'''
        with tempfile.TemporaryDirectory() as root:
            grammar = Path(root) / 'List.g4'
            grammar.write_text(LIST_GRAMMAR, encoding='utf-8')
            rules = convert.from_antlr([str(grammar)], 'list', spaces=[',', 'item.NUMBER'])

        self.assertEqual(rules['list'][0][0], ' ')
        self.assertEqual(rules['list'][0][-2], ' ')
        self.assertNotEqual(rules['list__h0'][1][0], ' ')
        self.assertEqual(rules['item'], [[Nt('NUMBER')], [Nt('list')]])

    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_from_antlr_leaves_no_space_after_the_after_tokens(self) -> None:
        '''Verify that the space after an after: token goes, also from the nonterminal that follows it.'''
        with tempfile.TemporaryDirectory() as root:
            grammar = Path(root) / 'List.g4'
            grammar.write_text(LIST_GRAMMAR, encoding='utf-8')
            rules = convert.from_antlr([str(grammar)], 'list', spaces=['after:[', ','])
            assignment = Path(root) / 'Splat.g4'
            assignment.write_text("grammar Splat;\nsplat : '*' '=' NAME ;\nNAME : [a-z]+ ;\n", encoding='utf-8')
            splat = convert.from_antlr([str(assignment)], 'splat', spaces=['after:*'])
            method = Path(root) / 'Definition.g4'
            method.write_text("grammar Definition;\ndefinition : 'def' (NAME '.')? NAME ;\nNAME : [a-z]+ ;\n", encoding='utf-8')
            definition = convert.from_antlr([str(method)], 'definition', spaces=['after:.'])

        # The first item is a copy without the space before it, and an empty list is written as `[]`.
        opening, closing = rules['list'][0][1], rules['list'][0][-1]
        self.assertEqual((rules[opening.name], rules[closing.name]), ([['[']], [[']']]))
        self.assertEqual(rules['list'], [[' ', opening, Nt('list__h1__glued'), ' ', closing], [' ', opening, closing]])
        self.assertEqual(rules['list__h1__glued'], [[Nt('item__glued'), Nt('list__h0')]])
        self.assertEqual(rules['item__glued'], [[Nt('NUMBER')], [Nt('list__glued')]])
        self.assertEqual(rules['list__glued'][0][0], opening)
        # The items after a comma keep their space.
        self.assertEqual(rules['item'][0], [' ', Nt('NUMBER')])
        # An optional part that ends with an after: token is either left out, or filled and followed by no space.
        keyword, dot = definition['definition'][0][1], definition['definition__h0__filled'][0][-1]
        self.assertEqual((definition[keyword.name], definition[dot.name]), ([['def']], [['.']]))
        self.assertEqual(definition['definition'], [
            [' ', keyword, ' ', Nt('NAME')],
            [' ', keyword, Nt('definition__h0__filled'), Nt('NAME')],
        ])
        self.assertEqual(definition['definition__h0__filled'], [[' ', Nt('NAME'), ' ', dot]])
        # The space before an `=` stays.
        star, equals = splat['splat'][0][1], splat['splat'][0][3]
        self.assertEqual((splat[star.name], splat[equals.name]), ([['*']], [['=']]))
        self.assertEqual(splat['splat'], [[' ', star, ' ', equals, ' ', Nt('NAME')]])

    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_from_antlr_takes_whitespace_literals_for_separators(self) -> None:
        '''Verify that a whitespace literal of a parser rule is a terminal of the rule, not a token.'''
        with tempfile.TemporaryDirectory() as root:
            grammar = Path(root) / 'Pair.g4'
            grammar.write_text("grammar Pair;\npair : NAME ' ' NAME '\\n' ;\nNAME : [a-z]+ ;\n", encoding='utf-8')
            rules = convert.from_antlr([str(grammar)], 'pair', spaces=False)

        self.assertEqual(rules['pair'], [[Nt('NAME'), ' ', Nt('NAME'), '\n']])
        self.assertNotIn('T__0', rules)


if __name__ == '__main__':
    unittest.main()
