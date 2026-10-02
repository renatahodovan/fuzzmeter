# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Convert ANTLR grammars into one plain BNF and emit it in the formats of BNF-based fuzzers.

Every BNF-based fuzzer of a campaign is given the same context-free grammar, derived
mechanically from the benchmark's ANTLR grammar, so that a difference between two
fuzzers is not a difference between two hand-written grammars. The conversion:

- keeps every parser and lexer rule as a nonterminal and turns every alternation and
  quantifier inside a rule into a helper nonterminal (quantifiers become right
  recursion);
- expands character sets into single-character alternatives, restricted to tab,
  newline, carriage return and printable ASCII (a set without such a character keeps
  its first character);
- follows every token of a parser rule by one space, as Grammarinator's
  SimpleSpaceSerializer does, unless the grammar spells out its whitespace itself, as
  XML or regular expressions need;
- drops actions, predicates and EOF, inlines labeled alternatives, and removes
  unproductive and unreachable nonterminals;
- turns every token into a fixed set of strings: its literal alternatives and strings
  sampled from its other alternatives (see :func:`tokenize`), so that every fuzzer
  generates the same tokens, as the grammars that the fuzzers ship enumerate theirs.

The tool-specific emitters only change the notation, except where a format cannot
express something: Gramatron gets an epsilon-free grammar.
'''

from __future__ import annotations

import argparse
import itertools
import json
import os
import random
import sys

from collections.abc import Collection
from pathlib import Path
from typing import Any, NamedTuple


class Nt(NamedTuple):
    '''Reference to a nonterminal.'''

    name: str


Symbol = str | Nt
Rules = dict[str, list[list[Symbol]]]
'''Nonterminal name to alternatives; the first key is the start symbol.'''

START = 'start'
ALLOWED_CODEPOINTS = frozenset([0x09, 0x0a, 0x0d, *range(0x20, 0x7f)])
GRAMATRON_ESCAPES = {"'": '\x01', '\n': '\x02'}
'''Stand-ins for the characters that Gramatron's preprocessor cannot read inside a terminal.'''

FORMATS = ('bnf', 'grammar_mutator', 'nautilus', 'nautilus_python', 'gramatron', 'antlr')
TOKENS = 100
'''The number of strings sampled from the alternatives of a token that are not literals.'''


def from_antlr(grammars: list[str], rule: str, *, spaces: bool | Collection[str] = True) -> Rules:
    '''Build the BNF of the ``rule`` of the given ANTLR grammars.

    A whitespace literal in a parser rule (e.g., ``' '``) is a terminal of the grammar, not a token, so a grammar can spell
    out its own spacing, with ``spaces=False``.

    With ``spaces``, every token of a parser rule is followed by a space. A collection of the names or texts of
    tokens, instead of ``True``, puts a space before every token of a parser rule but these tight ones, for
    the languages where a space is part of the syntax, e.g., ``foo(1)`` is not ``foo (1)``. An entry of the form
    ``rule.token`` makes the token tight only in that parser rule. An entry of the form ``after:token`` (or
    ``after:rule.token``) leaves no space after the token instead, e.g., for the unary minus of ``foo -1``, which is
    not ``foo - 1`` (see :func:`space_before`).
    '''
    tight = None if isinstance(spaces, bool) else set(spaces)
    spaces = spaces is True
    # Grammarinator is only needed for reading ANTLR grammars, the emitters work without it.
    from grammarinator.tool.processor import ProcessorTool  # noqa: PLC0415

    g4_files = [grammar for grammar in grammars if grammar.endswith('.g4')]
    if not g4_files:
        raise ValueError('No .g4 grammar files were given')
    lexer_root, parser_root = ProcessorTool.parse_grammars(g4_files, str(Path(g4_files[0]).resolve().parent))
    graph = ProcessorTool.build_graph(False, lexer_root, parser_root, None, rule)

    # The fuzzers that need a fixed start symbol all call it start.
    rules: Rules = {} if graph.default_rule == START else {START: [[Nt(graph.default_rule)]]}
    helper_counts: dict[str, int] = {}
    pending = [graph.vertices[(graph.default_rule,)]]

    def helper(owner: str, alternatives: list[list[Symbol]]) -> Nt:
        index = helper_counts.get(owner, 0)
        helper_counts[owner] = index + 1
        name = f'{owner}__h{index}'
        rules[name] = alternatives
        return Nt(name)

    def charset(index: int) -> Nt:
        name = f'cs__{index}'
        if name not in rules:
            ranges = graph.charsets[index]
            chars = [chr(c) for start, stop in ranges for c in range(start, min(stop, 0x80)) if c in ALLOWED_CODEPOINTS]
            rules[name] = [[c] for c in chars] or [[chr(ranges[0][0])]]
        return Nt(name)

    def quantifier(owner: str, body: list[Symbol], start: int, stop: float) -> list[Symbol]:
        # Mandatory repetitions are spelled out, the optional rest becomes right recursion.
        if stop == float('inf'):
            star = helper(owner, [])
            rules[star.name] = [[], [*body, star]]
            return [*body * start, star]
        rest: list[Symbol] = []
        for _ in range(int(stop) - start):
            rest = [helper(owner, [[], [*body, *rest]])]
        return [*body * start, *rest]

    def sequence(nodes: list[Any], owner: str, parser: bool) -> list[Symbol]:
        result: list[Symbol] = []
        for node in nodes:
            kind = type(node).__name__
            if kind == 'UnparserRuleNode' and len(node.id) > 1:
                # A labeled alternative is a rule only for Grammarinator's sake; inline it.
                result.extend(sequence(node.out_neighbours, owner, parser))
            elif kind in ('UnparserRuleNode', 'UnlexerRuleNode'):
                pending.append(node)
                result.append(Nt(node.name))
                if spaces and parser and kind == 'UnlexerRuleNode':
                    result.append(' ')
            elif kind == 'LiteralNode':
                if node.src:
                    result.append(node.src)
                    if spaces and parser:
                        result.append(' ')
            elif kind == 'CharsetNode':
                result.append(charset(node.charset))
            elif kind == 'AlternationNode':
                result.append(helper(owner, alternatives(node, owner, parser)))
            elif kind == 'QuantifierNode':
                result.extend(quantifier(owner, sequence(node.out_neighbours, owner, parser), node.start, node.stop))
            # LambdaNode, ImagRuleNode (EOF), ActionNode and VariableNode produce nothing.
        return result

    def alternatives(alternation: Any, owner: str, parser: bool) -> list[list[Symbol]]:
        return [sequence(alternative.out_neighbours, owner, parser) for alternative in alternation.out_neighbours]

    while pending:
        node = pending.pop()
        if node.name in rules:
            continue
        if node.name == START:
            raise ValueError(f'Rule {START!r} clashes with the start symbol of the converted grammar')
        rules[node.name] = []  # Reserve the name before recursing into the body.
        parser = type(node).__name__ == 'UnparserRuleNode'
        body = node.out_neighbours
        if len(body) == 1 and type(body[0]).__name__ == 'AlternationNode':
            rules[node.name] = alternatives(body[0], node.name, parser)
        else:
            rules[node.name] = [sequence(body, node.name, parser)]

    # A whitespace literal of a parser rule is a separator that the grammar spells out, not a token.
    blank = {name: alternatives[0][0] for name, alternatives in rules.items() if name.startswith('T__') and len(alternatives) == 1
             and len(alternatives[0]) == 1 and isinstance(alternatives[0][0], str) and alternatives[0][0].isspace()}
    for alternatives in rules.values():
        for alternative in alternatives:
            alternative[:] = [blank.get(symbol.name, symbol) if isinstance(symbol, Nt) else symbol for symbol in alternative]
    rules = prune(rules)
    return rules if tight is None else space_before(rules, tight)


def space_before(rules: Rules, tight: set[str]) -> Rules:
    '''Put a space before the tokens of the parser rules, but the ones in ``tight``, see :func:`from_antlr`.

    The space that an ``after:`` entry of ``tight`` leaves out after a token is the space before the next token, which
    may be the first token of the nonterminal that follows: that nonterminal is replaced by a copy of it, named
    ``<rule>__glued``, whose alternatives start without a space. An optional helper in front is either left out or
    replaced by its copy without its empty alternative, so that the space goes from the symbol after it in the first
    case. An optional helper whose alternatives end with such a token is likewise either left out, keeping the space
    of the symbol after it, or replaced by its copy without its empty alternative, ``<helper>__filled``, which leaves
    no space after it (``def self.name``). The space before an ``=`` stays (``* = 1``).
    '''
    after = {entry.removeprefix('after:') for entry in tight if entry.startswith('after:')}
    tight = {entry for entry in tight if not entry.startswith('after:')}

    def lexical(name: str) -> bool:
        return name[0].isupper() or name.startswith('cs__')

    def names(symbol: Symbol) -> set[str]:
        # A token is named by its rule or by its text if it is a literal.
        if isinstance(symbol, str):
            return {symbol}
        literal = ''.join(rules[symbol.name][0]) if len(rules[symbol.name]) == 1 and all(isinstance(s, str) for s in rules[symbol.name][0]) else symbol.name
        return {symbol.name, literal}

    for name, alternatives in rules.items():
        if lexical(name):
            continue
        owner = name.split('__h')[0]
        for alternative in alternatives:
            spaced: list[Symbol] = []
            for symbol in alternative:
                if (isinstance(symbol, str) or lexical(symbol.name)) and not any(
                        token in tight or f'{owner}.{token}' in tight for token in names(symbol)):
                    spaced.append(' ')
                spaced.append(symbol)
            alternative[:] = spaced
    if not after:
        return rules

    nullable: set[str] = set()
    changed = True
    while changed:
        changed = False
        for name, alternatives in rules.items():
            if name not in nullable and any(all(isinstance(s, Nt) and s.name in nullable for s in alt) for alt in alternatives):
                nullable.add(name)
                changed = True

    ends_glued: dict[str, bool] = {}

    def glues(symbol: Symbol, owner: str) -> bool:
        # A token of an after: entry, or a nonterminal that cannot be empty and all of whose alternatives end with
        # one. A nonterminal that can be empty keeps the space after it, which is the space after the symbol before
        # it if it is empty (`def (self.)? name`).
        if isinstance(symbol, str) or lexical(symbol.name):
            return any(token in after or f'{owner}.{token}' in after for token in names(symbol))
        name = symbol.name.removesuffix('__glued')  # A copy ends as its rule does.
        if name in nullable:
            return False
        if name not in ends_glued:
            ends_glued[name] = False  # A rule that ends with itself does not glue.
            ends = [alt[-1] for alt in rules[name] if alt]
            ends_glued[name] = bool(ends) and all(glues(end, name.split('__h')[0]) for end in ends)
        return ends_glued[name]

    pending: list[str] = []

    def strip(sequence: list[Symbol]) -> list[list[Symbol]]:
        # The ways to write the sequence without the space in front of it.
        if not sequence:
            return [[]]
        first = sequence[0]
        if first == ' ':
            return [sequence] if len(sequence) > 1 and '=' in names(sequence[1]) else [sequence[1:]]
        if isinstance(first, str) or lexical(first.name):
            return [sequence]
        glued = first.name if first.name.endswith('__glued') else f'{first.name}__glued'
        if glued not in rules and glued not in pending:
            pending.append(glued)
        variants = [[Nt(glued), *sequence[1:]]]
        if '__h' in first.name and first.name in nullable:
            variants.extend(strip(sequence[1:]))
        return variants

    def filled(symbol: Symbol) -> str | None:
        # The copy of an optional helper without its empty alternative, if its other alternatives all glue.
        if isinstance(symbol, str) or '__h' not in symbol.name or symbol.name not in nullable:
            return None
        name = f'{symbol.name}__filled'
        if name not in rules:
            owner = symbol.name.split('__h')[0]
            alternatives = [alt for alt in rules[symbol.name] if alt]
            if not alternatives or not all(glues(alt[-1], owner) for alt in alternatives):
                return None
            rules[name] = [result for alt in alternatives for result in glue(alt, owner)]
        return name

    def glue(alternative: list[Symbol], owner: str, start: int = 0) -> list[list[Symbol]]:
        # The alternative without the spaces after the glueing symbols from ``start`` on.
        for index in range(start, len(alternative) - 1):
            symbol = alternative[index]
            if glues(symbol, owner):
                return [result for tail in strip(alternative[index + 1:])
                        for result in glue([*alternative[:index + 1], *tail], owner, index + 1)]
            copy = filled(symbol)
            if copy:
                head, tail = alternative[:index], alternative[index + 1:]
                return [*glue([*head, *tail], owner, index), *glue([*head, Nt(copy), *tail], owner, index)]
        return [alternative]

    for name in list(rules):
        if not lexical(name):
            owner = name.split('__h')[0]
            rules[name] = [result for alternative in rules[name] for result in glue(alternative, owner)]
    while pending:
        glued = pending.pop()
        base = glued.removesuffix('__glued')
        rules[glued] = []  # Reserve the name, the copy of a recursive rule refers to itself.
        rules[glued] = [variant for alternative in rules[base] for variant in strip(alternative) if variant or '__h' not in base]
    return rules


def prune(rules: Rules) -> Rules:
    '''Remove unproductive alternatives and nonterminals, then unreachable nonterminals.'''
    productive: set[str] = set()
    changed = True
    while changed:
        changed = False
        for name, alts in rules.items():
            if name not in productive and any(_productive(alt, productive) for alt in alts):
                productive.add(name)
                changed = True

    start = next(iter(rules))
    if start not in productive:
        raise ValueError(f'The start symbol {start!r} derives no finite string')

    reachable = [start]
    seen = {start}
    for name in reachable:
        for alt in rules[name]:
            for symbol in alt:
                if isinstance(symbol, Nt) and symbol.name in productive and symbol.name not in seen:
                    seen.add(symbol.name)
                    reachable.append(symbol.name)
    return {name: [alt for alt in rules[name] if _productive(alt, productive)] for name in reachable}


def _productive(alternative: list[Symbol], productive: set[str]) -> bool:
    return all(not isinstance(symbol, Nt) or symbol.name in productive for symbol in alternative)


def tokenize(rules: Rules, samples: int, seed: int = 0) -> Rules:
    '''Turn every token (ANTLR lexer rule used by a parser rule) into a fixed set of strings.

    A token keeps its literal alternatives, and its other alternatives are replaced by
    ``samples`` strings sampled from them. A case-insensitive keyword needs only its lower
    and upper case forms. This makes character-level tokens finite for fuzzers built around
    finite automata (Gramatron). Sampling is deterministic.
    '''
    rng = random.Random(seed)
    shortest = _shortest_strings(rules)
    case_chars = {
        name for name, alts in rules.items()
        if len(alts) == 2 and all(len(alt) == 1 and isinstance(alt[0], str) and len(alt[0]) == 1 for alt in alts)
        and alts[0][0].isalpha() and alts[0][0].lower() == alts[1][0].lower() and alts[0][0] != alts[1][0]
    }

    def sample(alternative: list[Symbol], depth: int) -> str:
        return ''.join(
            (shortest[s.name] if depth > 30 else sample(rng.choice(rules[s.name]), depth + 1)) if isinstance(s, Nt) else s
            for s in alternative
        )

    result = dict(rules)
    for token in _tokens(rules):
        literals = [''.join(alt) for alt in rules[token] if not any(isinstance(s, Nt) for s in alt)]
        others = [alt for alt in rules[token] if any(isinstance(s, Nt) for s in alt)]
        strings = set(literals)
        sampled: set[str] = set()
        if others:
            if len(others) == 1 and others[0] and all(isinstance(s, Nt) and s.name in case_chars for s in others[0]):
                word = ''.join(rules[s.name][0][0] for s in others[0])
                sampled.update((word.lower(), word.upper())[:max(samples, 1)])
            else:
                sampled.add(min((''.join(shortest[s.name] if isinstance(s, Nt) else s for s in alt) for alt in others), key=len))
                for _ in range(samples * 4):
                    if len(sampled) >= samples:
                        break
                    sampled.add(sample(rng.choice(others), 0))
        texts = literals + sorted(sampled - strings)
        result[token] = [[text] if text else [] for text in dict.fromkeys(texts)]
    return prune(result)


def open_tokens(rules: Rules) -> set[str]:
    '''Return the tokens that derive more than their literal alternatives, before :func:`tokenize`.

    The texts of these tokens in real inputs may be missing from their fixed sets of strings.
    '''
    return {token for token in _tokens(rules) if any(isinstance(s, Nt) for alt in rules[token] for s in alt)}


def _tokens(rules: Rules) -> list[str]:
    # ANTLR lexer rules start with an upper case letter; their helpers and character sets follow suit.
    lexical = {name for name in rules if name[0].isupper() or name.startswith('cs__')}
    return sorted({
        symbol.name
        for name, alts in rules.items() if name not in lexical
        for alt in alts for symbol in alt
        if isinstance(symbol, Nt) and symbol.name in lexical
    })


def _shortest_strings(rules: Rules) -> dict[str, str]:
    shortest: dict[str, str] = {}
    changed = True
    while changed:
        changed = False
        for name, alts in rules.items():
            for alt in alts:
                if all(not isinstance(s, Nt) or s.name in shortest for s in alt):
                    text = ''.join(shortest[s.name] if isinstance(s, Nt) else s for s in alt)
                    if name not in shortest or len(text) < len(shortest[name]):
                        shortest[name] = text
                        changed = True
    return shortest


def to_fuzzingbook(rules: Rules) -> dict[str, list[list[str]]]:
    '''Return the grammar in the Fuzzingbook/F1 notation, ``<name>`` keys to lists of symbol lists.'''
    keys = {f'<{name}>' for name in rules}
    result: dict[str, list[list[str]]] = {}
    for name, alts in rules.items():
        result[f'<{name}>'] = [
            [
                part
                for symbol in alt
                # A terminal that looks like a key would be read as a nonterminal; spell it out.
                for part in ([f'<{symbol.name}>'] if isinstance(symbol, Nt) else list(symbol) if symbol in keys else [symbol])
            ]
            for alt in alts
        ]
    return result


def to_grammar_mutator(rules: Rules) -> dict[str, list[list[str]]]:
    '''Return the grammar in Grammar-Mutator's JSON notation, the Fuzzingbook one with case-insensitive names.

    Grammar-Mutator turns every nonterminal into an upper-cased C enumerator, so names that
    differ only in case (e.g. ``identifier`` and ``Identifier``) get distinct spellings.
    '''
    names: dict[str, str] = {}
    used: set[str] = set()
    for name in rules:
        unique = name
        while unique.upper() in used:
            unique += '_'
        used.add(unique.upper())
        names[name] = unique
    return to_fuzzingbook({
        names[name]: [[Nt(names[s.name]) if isinstance(s, Nt) else s for s in alt] for alt in alts]
        for name, alts in rules.items()
    })


def to_nautilus(rules: Rules) -> list[list[str]]:
    '''Return the grammar in Nautilus's JSON notation, ``[nonterminal, format]`` pairs, start first.'''
    result: list[list[str]] = []
    literal_rules: dict[str, str] = {}

    def literal_rule(text: str) -> str:
        # Nautilus reads "\{" as an escaped brace, so a terminal ending in a backslash cannot
        # be followed by a nonterminal reference; such a terminal gets a rule of its own.
        if text not in literal_rules:
            literal_rules[text] = f'L_{len(literal_rules)}'
            result.append([literal_rules[text], _nautilus_escape(text)])
        return literal_rules[text]

    for name, alts in rules.items():
        for alt in alts:
            parts = []
            for index, symbol in enumerate(alt):
                if isinstance(symbol, Nt):
                    parts.append(f'{{R_{symbol.name}}}')
                elif symbol.endswith('\\') and index + 1 < len(alt) and isinstance(alt[index + 1], Nt):
                    parts.append(f'{{{literal_rule(symbol)}}}')
                else:
                    parts.append(_nautilus_escape(symbol))
            result.append([f'R_{name}', ''.join(parts)])
    # Literal rules were appended while their users were processed; Nautilus needs the start rule first.
    return sorted(result, key=lambda row: row[0].startswith('L_'))


def _nautilus_escape(text: str) -> str:
    return text.replace('{', '\\{').replace('}', '\\}')


def to_nautilus_python(rules: Rules, carriers: set[str]) -> str:
    '''Return the grammar as a Nautilus Python grammar, which can have regular expression rules.

    The rules are those of :func:`to_nautilus`, in the same order, then the START rule that a
    JSON grammar gets from the fuzzer, then a regular expression rule for every token of
    ``carriers`` (see :func:`open_tokens`), in sorted order: the alternation of the strings of the
    token. A node of a regular expression rule keeps its text, so it can hold the text of a token
    in a seed that the token does not list, and the fuzzer regenerates it from the token when it
    mutates it. As Nautilus picks the rules of a nonterminal and the branches of an alternation
    uniformly, the strings of the token keep their chances.
    '''
    lines = [f'ctx.rule({nonterminal!r}, {fmt!r})' for nonterminal, fmt in to_nautilus(rules)]
    lines.append(f"ctx.rule('START', {'{R_' + next(iter(rules)) + '}'!r})")
    for token in sorted(carriers & rules.keys()):
        regex = '|'.join(''.join(_regex_escape(c) for c in ''.join(alt)) for alt in rules[token])
        lines.append(f'ctx.regex({"R_" + token!r}, {regex!r})')
    return '\n'.join(lines) + '\n'


def _regex_escape(char: str) -> str:
    # The meta characters of the regex-syntax crate of Rust.
    return f'\\{char}' if char in '\\.+*?()|[]{}^$#&-~' else char


def to_gramatron(rules: Rules) -> dict[str, list[str]]:
    '''Return the grammar in the notation of Gramatron's preprocessor.

    Gramatron's GNF converter can handle neither empty alternatives, nor left recursion, nor
    single quotes and newlines inside terminals. Empty alternatives are eliminated, direct left
    recursion is turned into right recursion, and those characters are replaced by
    ``GRAMATRON_ESCAPES``, which :func:`restore_gramatron_escapes` turns back in the automaton.

    The stack limit of Gramatron's automaton construction counts the symbols of an alternative
    that are still to come, so a terminal costs as much as a nested rule. The runs of terminals
    and tokens (nonterminals that only derive single terminals) are therefore fused into one
    symbol, e.g., a token and the space after it, as long as a run holds at most one token with
    more than one alternative. The language stays the same, separators included.
    '''
    def terminal(text: str) -> str:
        for char, stand_in in GRAMATRON_ESCAPES.items():
            text = text.replace(char, stand_in)
        return f"'{text}'"

    return {
        f'n_{name}': [' '.join(f'n_{s.name}' if isinstance(s, Nt) else terminal(s) for s in alt) for alt in alts]
        for name, alts in _fused(_without_left_recursion(_without_epsilon(rules))).items()
    }


def restore_gramatron_escapes(automaton: Path) -> None:
    '''Turn ``GRAMATRON_ESCAPES`` back into the original characters in a Gramatron automaton file.'''
    def restore(value: Any) -> Any:
        if isinstance(value, str):
            for char, stand_in in GRAMATRON_ESCAPES.items():
                value = value.replace(stand_in, char)
            return value
        if isinstance(value, list):
            return [restore(item) for item in value]
        if isinstance(value, dict):
            return {key: restore(item) for key, item in value.items()}
        return value

    automaton.write_text(json.dumps(restore(json.loads(automaton.read_text(encoding='utf-8')))), encoding='utf-8')


def _without_epsilon(rules: Rules) -> Rules:
    nullable: set[str] = set()
    changed = True
    while changed:
        changed = False
        for name, alts in rules.items():
            if name not in nullable and any(all(isinstance(s, Nt) and s.name in nullable for s in alt) for alt in alts):
                nullable.add(name)
                changed = True

    result: Rules = {}
    for name, alts in rules.items():
        expanded: list[list[Symbol]] = []
        for alt in alts:
            optional = [i for i, s in enumerate(alt) if isinstance(s, Nt) and s.name in nullable]
            for dropped in itertools.product((False, True), repeat=len(optional)):
                omit = {i for i, drop in zip(optional, dropped, strict=True) if drop}
                candidate = [s for i, s in enumerate(alt) if i not in omit]
                if candidate and candidate not in expanded:
                    expanded.append(candidate)
        result[name] = expanded
    return prune(result)


def _without_left_recursion(rules: Rules) -> Rules:
    '''Turn the direct left recursion of an epsilon-free grammar into right recursion, without empty alternatives.'''
    result = dict(rules)
    for name, alts in rules.items():
        recursive = [alt[1:] for alt in alts if alt[0] == Nt(name) and len(alt) > 1]
        if recursive:
            others = [alt for alt in alts if alt[0] != Nt(name)]
            tail = Nt(f'{name}__tail')
            result[name] = others + [[*alt, tail] for alt in others]
            result[tail.name] = recursive + [[*alt, tail] for alt in recursive]

    leading = {name: {alt[0].name for alt in alts if isinstance(alt[0], Nt)} for name, alts in result.items()}
    for name in result:
        seen: set[str] = set()
        todo = list(leading[name])
        while todo:
            current = todo.pop()
            if current == name:
                raise ValueError(f'{name!r} is indirectly left-recursive')
            if current not in seen:
                seen.add(current)
                todo.extend(leading[current])
    return result


def _fused(rules: Rules) -> Rules:
    '''Fuse the runs of terminals and tokens of every alternative, see :func:`to_gramatron`.'''
    tokens = {
        name: [alt[0] for alt in alts if isinstance(alt[0], str)] for name, alts in rules.items()
        if all(len(alt) == 1 and isinstance(alt[0], str) for alt in alts)
    }
    result: Rules = {name: [] for name in rules}
    fused: dict[tuple[str, str, str], str] = {}

    def text(run: list[Symbol]) -> str:
        return ''.join(s if isinstance(s, str) else tokens[s.name][0] for s in run)

    def fuse(run: list[Symbol]) -> Symbol:
        choice = next((s for s in run if isinstance(s, Nt) and len(tokens[s.name]) > 1), None)
        if choice is None:
            return text(run)
        index = run.index(choice)
        prefix, name, suffix = text(run[:index]), choice.name, text(run[index + 1:])
        if (prefix, name, suffix) not in fused:
            fused[prefix, name, suffix] = f'{name}__fused{len(fused)}'
            result[fused[prefix, name, suffix]] = [[prefix + option + suffix] for option in tokens[name]]
        return Nt(fused[prefix, name, suffix])

    for name, alts in rules.items():
        for alt in alts:
            out: list[Symbol] = []
            run: list[Symbol] = []
            for symbol in alt:
                lexical = isinstance(symbol, str) or symbol.name in tokens
                choice = isinstance(symbol, Nt) and lexical and len(tokens[symbol.name]) > 1
                if run and (not lexical or (choice and any(isinstance(s, Nt) and len(tokens[s.name]) > 1 for s in run))):
                    out.append(fuse(run) if len(run) > 1 else run[0])
                    run = []
                if lexical:
                    run.append(symbol)
                else:
                    out.append(symbol)
            if run:
                out.append(fuse(run) if len(run) > 1 else run[0])
            result[name].append(out)
    return prune(result)


def to_antlr(rules: Rules, name: str) -> str:
    '''Return the grammar as a combined ANTLR grammar of parser rules over literals.'''
    def symbol(s: Symbol) -> str:
        return f'r_{s.name}' if isinstance(s, Nt) else _antlr_literal(s)

    # ATNwalk starts at a rule called start, other ANTLR tools at the first rule.
    lines = [f'grammar {name};', '', f'start : r_{next(iter(rules))} ;', '']
    for rule_name, alts in rules.items():
        lines.append(f'r_{rule_name}\n    : ' + '\n    | '.join(' '.join(symbol(s) for s in alt) for alt in alts) + '\n    ;\n')
    return '\n'.join(lines)


def _antlr_literal(text: str) -> str:
    # ANTLR counts the digits of a \u{...} escape from the start of the literal, so it rejects one
    # after the first few characters: the characters outside the BMP are written verbatim instead.
    escaped = ''.join(
        {'\\': '\\\\', "'": "\\'", '\n': '\\n', '\r': '\\r', '\t': '\\t'}.get(c)
        or (c if 0x20 <= ord(c) < 0x7f or ord(c) > 0xffff else f'\\u{ord(c):04X}')
        for c in text
    )
    return f"'{escaped}'"


def emit(rules: Rules, fmt: str, *, name: str = 'Grammar', carriers: set[str] | None = None) -> str:
    '''Return the text of the grammar in the selected format; ``carriers`` are for nautilus_python.'''
    if fmt == 'bnf':
        return json.dumps(to_fuzzingbook(rules), indent=1)
    if fmt == 'grammar_mutator':
        return json.dumps(to_grammar_mutator(rules), indent=1)
    if fmt == 'nautilus':
        return json.dumps(to_nautilus(rules), indent=1)
    if fmt == 'nautilus_python':
        return to_nautilus_python(rules, carriers or set())
    if fmt == 'gramatron':
        return json.dumps(to_gramatron(rules), indent=1)
    if fmt == 'antlr':
        return to_antlr(rules, name)
    raise ValueError(f'Unknown grammar format: {fmt!r}')


def convert(
    grammars: list[str], rule: str, fmt: str, out: Path, *, name: str = 'Grammar', tokens: int = TOKENS, spaces: bool = True,
) -> Path:
    '''Convert ANTLR grammars into a grammar file of the selected format.

    ``tokens`` strings are sampled for the alternatives of a token that are not literals;
    with 0, the tokens stay character-level. Without ``spaces``, the tokens of parser rules
    are not separated.
    '''
    rules = from_antlr(grammars, rule, spaces=spaces)
    carriers = set()
    if tokens > 0:
        carriers = open_tokens(rules)
        rules = tokenize(rules, tokens)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(emit(rules, fmt, name=name, carriers=carriers), encoding='utf-8')
    print(
        f'Converted {", ".join(os.path.basename(g) for g in grammars)} ({rule}) to {fmt}: '
        f'{len(rules)} nonterminals, {sum(len(alts) for alts in rules.values())} alternatives -> {out}',
        file=sys.stderr,
    )
    return out


def main() -> None:
    '''Command line entry point.'''
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('grammars', nargs='+', help='ANTLR grammar files (non-.g4 files are ignored)')
    parser.add_argument('--rule', required=True, help='start rule')
    parser.add_argument('--format', choices=FORMATS, default='bnf')
    parser.add_argument('--name', default='Grammar', help='grammar name (ANTLR output only)')
    parser.add_argument('--tokens', type=int, default=TOKENS, metavar='N',
                        help='sample N strings for the alternatives of a token that are not literals; 0 keeps the tokens')
    parser.add_argument('--no-spaces', dest='spaces', action='store_false', help='do not separate the tokens of parser rules')
    parser.add_argument('-o', '--out', type=Path, required=True)
    args = parser.parse_args()
    convert(args.grammars, args.rule, args.format, args.out, name=args.name, tokens=args.tokens, spaces=args.spaces)


if __name__ == '__main__':
    main()
