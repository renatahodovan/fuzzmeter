# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Parse seeds into trees as Grammar-Mutator parses its test cases, ahead of the fuzzing.

Grammar-Mutator translates its grammar into an ANTLR grammar (grammars/f1_g4_translate.py
writes grammars/Grammar.g4) and parses a test case that has no tree yet with the parser that the
ANTLR 4.8 C++ runtime generates of it, when AFL++ selects the test case
(``afl_custom_queue_get``); the tree goes to the trees directory next to the queue. Here the seeds
are parsed at build time instead, with the same ANTLR grammar, by the ANTLR Python runtime, and
the parse trees become trees as lib/antlr4_shim/antlr4_shim.cpp makes them:

- the lexer drops the characters that it cannot read, and the default error strategy of the
  parser recovers from syntax errors: the tokens that it skips are error nodes, and so are the
  tokens that it supposes missing, with the text ``<missing X>``;
- a terminal node, or an error node, is a terminal node (type 0) with the text of its token;
- a rule node has the index of its rule as its type (``entry`` is rule 0, the keys of the
  grammar follow from 1, as their node types do), and the number of the alternative that the
  parser entered less 1 as its alternative, which is 0xffffffff if the parser could not predict
  any;
- the root is the first child of the ``entry`` rule.

Grammar-Mutator gives no tree to a test case whose root is a terminal node (the ``entry`` rule
matched none of the start keys, and its children are error nodes), whose ``entry`` rule has no
children, or that ANTLR cannot read (e.g., it is not UTF-8). AFL++ then skips the test case
whenever it selects it, and Grammar-Mutator parses it again; if no seed has a tree, as no
JavaScript seed has with the JavaScript grammar of Grammar-Mutator, Grammar-Mutator mutates
nothing. Here such a seed gets a tree too, with its text in error nodes: its root is a node of
the first key of the grammar, the one that Grammar-Mutator generates from, with no alternative,
as the shim makes the node of a rule that the parser could not predict an alternative of, and
its subnodes are the children of the ``entry`` rule, or a single terminal node with the whole
seed if ANTLR cannot read it, or cannot parse it in :data:`fuzzers.bnf.seed_trees.SEED_TIMEOUT`.

The seed that the fuzzer starts from is the seed itself, as with Grammar-Mutator. With a
converted grammar, the seeds that have a derivation of it become the derivation and its text
instead (see :class:`fuzzers.bnf.seed_trees.Derivations`), and the others are parsed as above.
'''

from __future__ import annotations

import re

from pathlib import Path
from typing import Any, ClassVar

from antlr4 import CommonTokenStream, InputStream, ParserRuleContext
from antlr4 import Token as AntlrToken
from antlr4.tree.Tree import TerminalNode

from fuzzers.bnf import seed_trees
from fuzzers.bnf.seed_trees import Derivations, NoTree, Seed

START = 1
'''The node type of the first key of the grammar, the one that Grammar-Mutator generates from.'''
NO_ALTERNATIVE = 0xffffffff
'''The alternative of a rule node whose alternative the parser could not predict: 0 (ANTLR's invalid alternative number) less 1.'''


class GrammarMutatorTrees:
    '''Parse seeds with the ANTLR grammar ``g4`` that Grammar-Mutator translated its grammar into.

    With ``derivations``, the seeds that have a derivation of the converted grammar become the
    derivation, and only the others are parsed.
    '''

    def __init__(self, g4: Path, derivations: Derivations | None = None) -> None:
        self.g4 = g4
        self.derivations = derivations
        self.parser_classes: tuple[type, type] | None = None

    def key(self) -> bytes:
        return Path(__file__).read_bytes() + self.g4.read_bytes() + (self.derivations.key() if self.derivations else b'')

    def load(self, work_dir: Path) -> None:
        if self.derivations:
            self.derivations.load(work_dir)
        (work_dir / 'grammar_mutator').mkdir()
        lexer_class, parser_class = seed_trees.load_parser([str(self.g4)], work_dir / 'grammar_mutator')
        self.parser_classes = lexer_class, _with_alternatives(parser_class)

    def tree(self, path: Path) -> Seed:
        '''Return the tree of a seed, made in one of four ways.

        A seed is ``derived`` if it has a derivation of the converted grammar, ``parsed`` if its
        root is that of its parse tree, ``unparsed`` if its root is the first key with the
        children of the ``entry`` rule, and ``unread`` if its root is the first key with the
        whole seed.
        '''
        note = ''
        if self.derivations:
            try:
                return self.derivations.tree(path)
            except NoTree as e:
                note = f'{e}, '
        data = path.read_bytes()
        try:
            tree, how = seed_trees.timed(lambda: self.parse(data))
        except NoTree as e:
            tree, how, note = _start([_terminal(data)]), 'unread', f'{note}{e}'
        except Exception as e:
            tree, how, note = _start([_terminal(data)]), 'unread', f'{note}{type(e).__name__}: {e}'
        return Seed(data, tree, how, note.removesuffix(', '))

    def parse(self, data: bytes) -> tuple[bytes, str]:
        '''Return the tree of a seed, and whether its root is that of the parse tree or the first key.'''
        assert self.parser_classes is not None
        lexer_class, parser_class = self.parser_classes
        try:
            text = data.decode('utf-8')
        except UnicodeDecodeError as e:
            raise NoTree('not UTF-8') from e
        lexer = lexer_class(InputStream(text))
        lexer.removeErrorListeners()
        tokens = CommonTokenStream(lexer)
        tokens.fill()
        parser = parser_class(tokens)
        parser.removeErrorListeners()
        children = parser.entry().children or []
        if children and isinstance(children[0], ParserRuleContext):
            return _serialize(children[0]), 'parsed'
        return _start([_serialize(child) for child in children if not _is_eof(child)]), 'unparsed'


def _with_alternatives(parser_class: Any) -> type:
    # Grammar-Mutator generates its parser with RuleContextWithAltNum, whose rule nodes keep the
    # number of the alternative that the parser enters; the Python runtime has no such context,
    # so the parser keeps the numbers. The literal names of the tokens, which the texts of the
    # missing tokens quote, are C++ string literals there, whose escapes the compiler resolves,
    # but Python strings with the escapes of the ANTLR grammar here.
    class Parser(parser_class):  # type: ignore[misc]
        literalNames: ClassVar[list[str]] = [_unescape(name) for name in parser_class.literalNames]

        def enterOuterAlt(self, localctx: Any, altNum: int) -> None:
            super().enterOuterAlt(localctx, altNum)
            localctx.fm_alternative = altNum

    return Parser


def _unescape(literal: str) -> str:
    escapes = {'n': '\n', 'r': '\r', 't': '\t', 'b': '\b', 'f': '\f'}
    return re.sub(r'\\(u[0-9a-fA-F]{4}|.)',
                  lambda m: chr(int(m.group(1)[1:], 16)) if len(m.group(1)) == 5 else escapes.get(m.group(1), m.group(1)),
                  literal)


def _is_eof(node: Any) -> bool:
    return isinstance(node, TerminalNode) and node.getSymbol().type == AntlrToken.EOF


def _header(node_type: int, alternative: int, subnodes: int, value: bytes) -> bytes:
    return b''.join(n.to_bytes(4, 'little') for n in (node_type, alternative, subnodes, len(value))) + value


def _terminal(value: bytes) -> bytes:
    return _header(0, 0, 0, value)


def _start(subnodes: list[bytes]) -> bytes:
    return _header(START, NO_ALTERNATIVE, len(subnodes), b'') + b''.join(subnodes)


def _serialize(root: Any) -> bytes:
    '''Serialize a parse tree in preorder as Grammar-Mutator does, without recursion, as the trees may be deep.'''
    parts = []
    stack = [root]
    while stack:
        node = stack.pop()
        if isinstance(node, TerminalNode):
            # Error nodes are terminal nodes in the Python runtime.
            parts.append(_terminal(node.getText().encode('utf-8')))
            continue
        children = node.children or []
        alternative = (getattr(node, 'fm_alternative', 0) - 1) & 0xffffffff
        parts.append(_header(node.getRuleIndex(), alternative, len(children), b''))
        stack.extend(reversed(children))
    return b''.join(parts)
