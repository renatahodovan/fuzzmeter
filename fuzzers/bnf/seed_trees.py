# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Turn seeds into derivations of a grammar converted by convert.py.

The seeds are parsed with the ANTLR parser grammar of the benchmark, the one that Grammarinator
parses them with, by the ANTLR Python runtime. The rules of a converted grammar keep the names
of the ANTLR rules, so a parse tree can be matched against the grammar rule by rule: the
children of a rule node, its subrules and its tokens, are matched against the alternatives of
the rule and of the helper rules that the conversion made of the alternations and quantifiers
in the rule; the separator that the conversion puts after the tokens of parser rules (any whitespace
terminal of a parser rule) matches nothing, but keeps the whitespace that follows the token in the seed. The grammar may be
converted from a generation grammar that differs from the parser grammar, which the matching
tolerates in three ways:

- a token is a single node of the derivation: the alternative of its token rule that is its
  text, or, if the token rule does not list its text, a leaf of the token rule with the text,
  which the fuzzers regenerate from the token rule when they mutate it;
- a literal or a token of the grammar matches a subtree that consists of a single token with
  that text (e.g., the literal 'get' of a generation grammar matches the identifier that a
  parser grammar reads with a predicate);
- an empty rule node that the grammar cannot derive empty (e.g., the end of a JavaScript
  statement that automatic semicolon insertion makes empty) gets the shortest derivation of its
  rule.

A rule node also matches the copy of its rule without the space in front of it, ``<rule>__glued``,
which the conversion makes for the tokens that leave no space after them.

The text of a derivation, the canonical form of its seed, is the seed without its comments: a
comment becomes a space, or a newline if it spans lines. Trees that have no room for the
separators, as Nautilus's, separate the tokens as the converted grammar does. Seeds that do not
parse without errors have no derivation, and :class:`Derivations` leaves them out.
'''

from __future__ import annotations

import hashlib
import importlib
import json
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import zipfile

from collections.abc import Callable, Iterator
from pathlib import Path
from typing import Any, NamedTuple, Protocol, TypeVar, Union

from antlr4 import CommonTokenStream, FileStream
from antlr4 import Token as AntlrToken
from antlr4.atn.PredictionMode import PredictionMode
from antlr4.error.ErrorListener import ErrorListener
from antlr4.error.Errors import ParseCancellationException
from antlr4.error.ErrorStrategy import BailErrorStrategy
from antlr4.tree.Tree import TerminalNode

from . import convert
from .convert import Nt, Rules

ANTLR_JAR = os.environ.get('ANTLR_JAR', '/usr/local/lib/antlr-4.13.2-complete.jar')
'''The ANTLR tool, whose version must be that of the ANTLR Python runtime.'''
SEED_TIMEOUT = 300
'''The seconds that a seed may take; the ANTLR Python runtime takes a minute for the largest jerryscript seed.'''

T = TypeVar('T')

Derivation = tuple[str, Union[int, None], list[Union[str, 'Derivation']]]
'''A rule, the index of its alternative (``None`` for the leaf of a token), and its children.'''


class Rule:
    '''A rule node of a parse tree.'''

    __slots__ = ('children', 'name')

    def __init__(self, name: str, children: list[Rule | Token]) -> None:
        self.name = name
        self.children = children


class Token:
    '''A token of a parse tree, and the whitespace that follows it.'''

    __slots__ = ('name', 'space', 'text')

    def __init__(self, name: str, text: str, space: str = ' ') -> None:
        self.name = name
        self.text = text
        self.space = space


class NoDerivation(Exception):
    '''The grammar derives no tree matching a parse tree.'''


class _ErrorCounter(ErrorListener):
    def __init__(self) -> None:
        self.count = 0

    def syntaxError(self, recognizer: Any, offendingSymbol: Any, line: int, column: int, msg: str, e: Any) -> None:
        self.count += 1


def load_parser(grammars: list[str], work_dir: Path) -> tuple[type, type]:
    '''Generate the Python lexer and parser of ANTLR grammars in ``work_dir``, and return their classes.

    Python files among the grammars, the base classes of the lexer and the parser, are copied next
    to the generated modules.
    '''
    for grammar in grammars:
        shutil.copy2(grammar, work_dir)
    g4_files = [Path(grammar).name for grammar in grammars if grammar.endswith('.g4')]
    subprocess.check_call(['java', '-jar', ANTLR_JAR, '-Dlanguage=Python3', *g4_files], cwd=work_dir)
    sys.path.insert(0, str(work_dir))
    lexer = parser = None
    for g4_file in g4_files:
        kind, name = _grammar_header(work_dir / g4_file)
        # A combined grammar X generates XLexer and XParser, a lexer or a parser grammar X generates X.
        if kind != 'parser':
            lexer_name = name if kind else f'{name}Lexer'
            lexer = getattr(importlib.import_module(lexer_name), lexer_name)
        if kind != 'lexer':
            parser_name = name if kind else f'{name}Parser'
            parser = getattr(importlib.import_module(parser_name), parser_name)
    if lexer is None or parser is None:
        raise ValueError(f'No lexer and parser grammar among {grammars}')
    return lexer, parser


def _grammar_header(path: Path) -> tuple[str, str]:
    # Comments may precede the header.
    text = re.sub(r'/\*.*?\*/|//[^\n]*', '', path.read_text(encoding='utf-8'), flags=re.DOTALL)
    match = re.search(r'\b(?:(lexer|parser)\s+)?grammar\s+(\w+)\s*;', text)
    if not match:
        raise ValueError(f'No grammar header in {path}')
    return match.group(1) or '', match.group(2)


def parse(path: Path, lexer_class: type, parser_class: type, rule: str) -> tuple[Rule | None, float, float]:
    '''Parse a file and return its parse tree, or ``None`` if it has lexical or syntax errors, and the
    seconds that lexing and parsing took.'''
    errors = _ErrorCounter()
    start = time.perf_counter()
    lexer = lexer_class(FileStream(str(path), encoding='utf-8', errors='surrogateescape'))
    lexer.removeErrorListeners()
    lexer.addErrorListener(errors)
    tokens = CommonTokenStream(lexer)
    tokens.fill()
    lexed = time.perf_counter()
    lexical_errors = errors.count

    def attempt(sll: bool) -> tuple[Any, Any]:
        tokens.seek(0)
        parser = parser_class(tokens)
        parser.removeErrorListeners()
        parser.addErrorListener(errors)
        if sll:
            parser._interp.predictionMode = PredictionMode.SLL
            parser._errHandler = BailErrorStrategy()
        # The Python target renames the rules that clash with Python names, e.g., list to list_.
        return parser, (getattr(parser, rule, None) or getattr(parser, f'{rule}_'))()

    # The faster SLL prediction suffices for most inputs; the full LL prediction decides the rest.
    try:
        parser, tree = attempt(True)
    except ParseCancellationException:
        errors.count = lexical_errors
        parser, tree = attempt(False)
    parsed = time.perf_counter()
    if errors.count:
        return None, lexed - start, parsed - lexed

    def build(node: Any) -> Rule | Token | None:
        if isinstance(node, TerminalNode):
            symbol = node.getSymbol()
            if symbol.type == AntlrToken.EOF:
                return None
            names = parser.symbolicNames
            name = names[symbol.type] if symbol.type < len(names) else '<INVALID>'
            # The whitespace and the comments that the lexer hides after the token, a comment
            # replaced by a space, or by a newline if it spans lines.
            hidden = ''.join(
                token.text if token.text.isspace() else '\n' if '\n' in token.text else ' '
                for token in parser.getTokenStream().getHiddenTokensToRight(symbol.tokenIndex) or []
            )
            return Token(name, symbol.text, hidden or ' ')
        children = [build(child) for child in node.children or []]
        return Rule(parser.ruleNames[node.getRuleIndex()], [child for child in children if child is not None])

    root = build(tree)
    assert isinstance(root, Rule)
    return root, lexed - start, parsed - lexed


class Converter:
    '''Match parse trees against a converted grammar.

    ``open_tokens`` are the tokens whose texts the grammar may not list (see
    :func:`convert.open_tokens`), and ``separator`` the terminal that follows the tokens of parser
    rules, if any.
    '''

    def __init__(self, rules: Rules, open_tokens: set[str], separator: str | None) -> None:
        self.rules = rules
        self.open_tokens = open_tokens
        self.separator = separator
        self.shortest_alternatives: dict[str, int] | None = None
        self.repairs = 0

    def convert(self, root: Rule) -> Derivation:
        '''Return the derivation of the start symbol of the grammar that matches a parse tree.'''
        start = next(iter(self.rules))
        if root.name != start:
            root = Rule(start, [root])
        self.repairs = 0
        return self.rule(root, {})

    # Parser rules.

    def items(self, node: Rule) -> list[Rule | Token]:
        result: list[Rule | Token] = []
        for child in node.children:
            if isinstance(child, Rule) and child.name not in self.rules and f'{child.name}__glued' not in self.rules:
                # A rule that the conversion did not keep, e.g., one that the generation grammar lacks. A rule that
                # is only used through its copy without the leading space is kept as its copy.
                result.extend(self.items(child))
            else:
                result.append(child)
        return result

    def rule(self, node: Rule, cache: dict[tuple[int, str], Derivation], name: str | None = None) -> Derivation:
        # A rule node matches its rule or a copy of the rule that convert.space_before made (see match_symbol).
        name = name or node.name
        if (id(node), name) not in cache:
            items = self.items(node)
            matches = (tree for end, tree in self.match_name(name, items, 0, {}, cache) if end == len(items))
            tree = next(matches, None)
            if tree is None:
                if items:
                    children = ' '.join(f'{item.name}:{item.text!r}' if isinstance(item, Token) else item.name for item in items[:12])
                    raise NoDerivation(f'{name}: {len(items)} children do not match [{children}{" ..." if len(items) > 12 else ""}]')
                self.repairs += 1
                tree = self.shortest(name)
            cache[id(node), name] = tree
        return cache[id(node), name]

    def match_name(self, name: str, items: list[Rule | Token], pos: int, memo: dict[Any, _Lazy],
                   cache: dict[tuple[int, str], Derivation]) -> _Lazy:
        if (name, pos) not in memo:
            # The non-empty alternatives come first, so that the quantifiers that the conversion turned
            # into right recursion match greedily, as ANTLR's do, and the first full match is found early.
            alternatives = sorted(enumerate(self.rules[name]), key=lambda alt: not alt[1])
            memo[name, pos] = _Lazy(
                (end, (name, index, children))
                for index, alternative in alternatives
                for end, children in self.match_sequence(alternative, items, pos, memo, cache)
            )
        return memo[name, pos]

    def match_sequence(self, alternative: list[Any], items: list[Rule | Token], pos: int, memo: dict[Any, _Lazy],
                       cache: dict[tuple[int, str], Derivation]) -> Iterator[tuple[int, list[str | Derivation]]]:
        if not alternative:
            yield pos, []
            return
        for end, child in self.match_symbol(alternative[0], items, pos, memo, cache):
            for rest_end, rest in self.match_sequence(alternative[1:], items, end, memo, cache):
                yield rest_end, [child, *rest]

    def match_symbol(self, symbol: Any, items: list[Rule | Token], pos: int, memo: dict[Any, _Lazy],
                     cache: dict[tuple[int, str], Derivation]) -> Iterator[tuple[int, str | Derivation]]:
        item = items[pos] if pos < len(items) else None
        if isinstance(symbol, Nt) and '__h' in symbol.name and not _is_token(symbol.name):
            # A helper of the rule: an alternation or a quantifier inside it.
            yield from self.match_name(symbol.name, items, pos, memo, cache)
            return
        if item is None:
            if self.separates(symbol):
                yield pos, self.space(items, pos)
            return
        if isinstance(symbol, Nt) and not _is_token(symbol.name):
            # A copy of a rule without the space in front of it (<rule>__glued) matches the nodes of the rule.
            if isinstance(item, Rule) and item.name == symbol.name.removesuffix('__glued'):
                yield pos + 1, self.rule(item, cache, symbol.name)
            return
        token = item if isinstance(item, Token) else _single_token(item)
        if token is not None:
            if isinstance(symbol, Nt):
                tree = self.token(symbol.name, token)
                if tree is not None:
                    yield pos + 1, tree
            elif token.text == symbol:
                yield pos + 1, symbol
        if self.separates(symbol):
            yield pos, self.space(items, pos)

    def separates(self, symbol: Any) -> bool:
        # The separators are the whitespace terminals of the grammar, a space or a newline that the grammar spells out.
        return self.separator is not None and isinstance(symbol, str) and symbol != '' and symbol.isspace()

    def space(self, items: list[Rule | Token], pos: int) -> str:
        # The separator follows a token, which keeps the whitespace of the seed there.
        previous = items[pos - 1] if pos > 0 else None
        token = previous if isinstance(previous, Token) else _single_token(previous) if previous else None
        return token.space if token else self.separator or ''

    def token(self, name: str, token: Token) -> Derivation | None:
        for index, alternative in enumerate(self.rules[name]):
            if ''.join(alternative) == token.text:
                return name, index, list(alternative)
        if token.name == name and name in self.open_tokens:
            return name, None, [token.text]
        return None

    # Repairs.

    def shortest(self, name: str) -> Derivation:
        if self.shortest_alternatives is None:
            cost: dict[str, int] = {}
            best: dict[str, int] = {}
            changed = True
            while changed:
                changed = False
                for rule, alternatives in self.rules.items():
                    for index, alternative in enumerate(alternatives):
                        if all(not isinstance(s, Nt) or s.name in cost for s in alternative):
                            length = sum(cost[s.name] if isinstance(s, Nt) else len(s) for s in alternative)
                            if rule not in cost or length < cost[rule]:
                                cost[rule], best[rule] = length, index
                                changed = True
            self.shortest_alternatives = best
        index = self.shortest_alternatives[name]
        return name, index, [self.shortest(s.name) if isinstance(s, Nt) else s for s in self.rules[name][index]]


def _is_token(name: str) -> bool:
    # ANTLR lexer rules start with an upper case letter, as convert.py relies on.
    return name[0].isupper()


def _single_token(node: Rule) -> Token | None:
    children: list[Rule | Token] = [node]
    while len(children) == 1 and isinstance(children[0], Rule):
        children = children[0].children
    return children[0] if len(children) == 1 and isinstance(children[0], Token) else None


class _Lazy:
    '''The results of a generator, produced on demand and kept for the next iterations.'''

    def __init__(self, generator: Iterator[Any]) -> None:
        self.generator: Iterator[Any] | None = generator
        self.results: list[Any] = []
        self.running = False

    def __iter__(self) -> Iterator[Any]:
        index = 0
        while True:
            if index < len(self.results):
                yield self.results[index]
                index += 1
            elif self.generator is None or self.running:
                # A rule that reaches itself without consuming anything adds nothing new.
                return
            else:
                self.running = True
                try:
                    self.results.append(next(self.generator))
                except StopIteration:
                    self.generator = None
                finally:
                    self.running = False


def text(derivation: str | Derivation) -> str:
    '''Return the text that a derivation derives.'''
    if isinstance(derivation, str):
        return derivation
    return ''.join(text(child) for child in derivation[2])


class NoTree(Exception):
    '''A seed gets no tree.'''


class Seed(NamedTuple):
    '''The tree of a seed, the form of the seed that the fuzzer starts from, and how they were made.'''

    data: bytes
    tree: bytes
    how: str
    note: str = ''


class SeedTrees(Protocol):
    '''What turns the seeds of a fuzzer into trees.'''

    def key(self) -> bytes:
        '''Return everything that the trees depend on but the seeds and this module, e.g., grammars and code.'''

    def load(self, work_dir: Path) -> None:
        '''Make the parsers in ``work_dir``, before the workers fork.'''

    def tree(self, path: Path) -> Seed:
        '''Return the tree of a seed, or raise :class:`NoTree` to leave the seed out.'''


def timed(function: Callable[[], T]) -> T:
    '''Return the result of a function, or raise :class:`NoTree` if it takes more than :data:`SEED_TIMEOUT`.

    The function runs in a thread with a deep stack, as deeply nested seeds need deep recursion,
    both in the ANTLR runtime and in the converter. A function that takes too long is abandoned;
    its thread dies with the worker.
    '''
    result: list[Any] = []

    def run() -> None:
        try:
            result.append((True, function()))
        except BaseException as e:
            # The exception is raised in the caller.
            result.append((False, e))

    sys.setrecursionlimit(1 << 20)
    threading.stack_size(1 << 29)
    thread = threading.Thread(target=run, daemon=True)
    thread.start()
    thread.join(SEED_TIMEOUT)
    if thread.is_alive():
        raise NoTree(f'timeout after {SEED_TIMEOUT} s')
    done, value = result[0]
    if not done:
        raise value
    return value


class Derivations:
    '''Turn seeds into derivations of a converted grammar, serialized by ``write_tree``.

    The seed that the fuzzer starts from is the canonical form of the seed, the text of its
    derivation. ``open_tokens`` and ``separator`` are those of :class:`Converter`.
    '''

    def __init__(self, *, parser_grammars: list[str], rule: str, rules: Rules, open_tokens: set[str],
                 separator: str | None, write_tree: Callable[[Derivation], bytes]) -> None:
        self.parser_grammars = parser_grammars
        self.rule = rule
        self.converter = Converter(rules, open_tokens, separator)
        self.write_tree = write_tree
        self.parser_classes: tuple[type, type] | None = None

    def key(self) -> bytes:
        c = self.converter
        return b''.join([
            *(Path(path).read_bytes() for path in self.parser_grammars),
            Path(convert.__file__).read_bytes(),
            repr((self.rule, c.rules, sorted(c.open_tokens), c.separator)).encode('utf-8'),
        ])

    def load(self, work_dir: Path) -> None:
        (work_dir / 'parser').mkdir()
        self.parser_classes = load_parser(self.parser_grammars, work_dir / 'parser')

    def tree(self, path: Path) -> Seed:
        assert self.parser_classes is not None
        lexer_class, parser_class = self.parser_classes

        def derive() -> Derivation:
            tree, _, _ = parse(path, lexer_class, parser_class, self.rule)
            if tree is None:
                raise NoTree('syntax error')
            try:
                return self.converter.convert(tree)
            except NoDerivation as e:
                raise NoTree(f'no derivation ({e})') from e

        try:
            derivation = timed(derive)
        except NoTree:
            raise
        except Exception as e:
            raise NoTree(f'{type(e).__name__}: {e}') from e
        return Seed(text(derivation).encode('utf-8', errors='surrogateescape'), self.write_tree(derivation), 'derived')


def build(*, out_dir: Path, dest: Path, seed_trees: SeedTrees, cache_trees: bool = True) -> None:
    '''Turn the seed corpora of the targets in ``out_dir`` into trees.

    For every ``<target>_seed_corpus.zip``, ``dest/<target>/seeds`` gets the form of every seed
    that has a tree that the fuzzer starts from, and ``dest/<target>/trees`` its tree, both under
    the name of the seed.

    Parsing takes minutes, so the result is cached in the fuzzer build cache, as the seed trees of
    Grammarinator are, under a key of everything it depends on: the seeds, what the trees depend
    on, the destination, which tells the format, and the code. Without ``cache_trees``, the trees
    are made anew and not cached, as the measurement of the parsing needs. Either way,
    ``dest/<target>/seedstats.json`` and a ``[seedstats]`` line of the build log give how many seeds
    got a tree and how long the parser generation and each seed took.
    '''
    cache = Path(os.environ.get('FM_FUZZER_BUILD_CACHE_DIR', '/var/cache/fuzzmeter/fuzzer-build')) / 'seed-trees'
    loaded = False
    with tempfile.TemporaryDirectory(prefix='seed_trees_') as tmp:
        work = Path(tmp)
        for archive in sorted(out_dir.glob('*_seed_corpus.zip')):
            target = archive.name.removesuffix('_seed_corpus.zip')
            for kind in ('seeds', 'trees'):
                shutil.rmtree(dest / target / kind, ignore_errors=True)
                (dest / target / kind).mkdir(parents=True)
            key = hashlib.sha256()
            for path in (archive, Path(__file__)):
                key.update(path.read_bytes())
            key.update(seed_trees.key())
            key.update(dest.name.encode('utf-8'))
            cached = cache / f'{key.hexdigest()}.zip'
            if cache_trees and cached.is_file():
                with zipfile.ZipFile(cached) as zf:
                    zf.extractall(dest / target)
                print(f'{target}: reused the cached seed trees {cached.name}', flush=True)
                continue
            load_seconds = 0.0
            if not loaded:
                started = time.perf_counter()
                seed_trees.load(work)
                load_seconds = time.perf_counter() - started
                loaded = True
            seeds = work / target
            with zipfile.ZipFile(archive) as zf:
                zf.extractall(seeds)
            paths = sorted(path for path in seeds.rglob('*') if path.is_file())
            global _job  # noqa: PLW0603
            _job = (seed_trees, dest / target)
            jobs = int(os.environ.get('FM_BUILD_JOBS', '1'))
            print(f'{target}: turning {len(paths)} seeds into trees with {jobs} jobs', flush=True)
            results: list[tuple[str, str, float]] = []
            started = time.perf_counter()
            # The children inherit the job, and the parsers, by forking.
            with multiprocessing.get_context('fork').Pool(jobs) as pool:
                tasks = [(path, path.relative_to(seeds).as_posix().replace('/', '_')) for path in paths]
                # The parse time of the seeds varies a lot, so the workers take them one by one.
                for result in pool.imap(_seed_tree, tasks, chunksize=1):
                    results.append(result)
                    if len(results) % 100 == 0:
                        print(f'{target}: {len(results)} of {len(paths)} seeds done', flush=True)
            wall = time.perf_counter() - started
            counts: dict[str, int] = {}
            reasons: dict[str, int] = {}
            for path, (how, note, _) in zip(paths, results, strict=True):
                counts[how] = counts.get(how, 0) + 1
                if note:
                    print(f'{target}: {path.relative_to(seeds)}: {how}: {note}', flush=True)
                    if how == 'left out':
                        reason = re.sub(r'\(.*', '', note).strip()[:60]
                        reasons[reason] = reasons.get(reason, 0) + 1
            print(f'{target}: {len(paths)} seeds: '
                  + ', '.join(f'{count} {how}' for how, count in sorted(counts.items())), flush=True)
            seconds = sorted(s for _, _, s in results)
            stats = {
                'format': dest.name, 'target': target, 'seeds': len(paths), 'counts': counts,
                'reasons': reasons, 'jobs': jobs, 'load_seconds': round(load_seconds, 3),
                'wall_seconds': round(wall, 3), 'cpu_seconds': round(sum(seconds), 3),
                'median_seconds': round(seconds[len(seconds) // 2], 4) if seconds else None,
                'p90_seconds': round(seconds[int(len(seconds) * 0.9)], 4) if seconds else None,
                'max_seconds': round(seconds[-1], 3) if seconds else None,
                'per_seed': {path.relative_to(seeds).as_posix(): [how, round(s, 4)]
                             for path, (how, _, s) in zip(paths, results, strict=True)},
            }
            (dest / target / 'seedstats.json').write_text(json.dumps(stats) + '\n')
            print('[seedstats] ' + json.dumps({k: v for k, v in stats.items() if k != 'per_seed'}), flush=True)
            if not cache_trees:
                continue
            try:
                cache.mkdir(parents=True, exist_ok=True)
                partial = cached.with_suffix('.tmp')
                with zipfile.ZipFile(partial, 'w', compression=zipfile.ZIP_DEFLATED) as zf:
                    for path in sorted((dest / target).rglob('*')):
                        zf.write(path, path.relative_to(dest / target))
                partial.replace(cached)
            except OSError as e:
                print(f'{target}: the seed trees are not cached: {e}', flush=True)


_job: tuple[SeedTrees, Path] | None = None


def _seed_tree(task: tuple[Path, str]) -> tuple[str, str, float]:
    '''Write the form and the tree of a seed, and return how they were made, or why they were not, and the seconds it took.'''
    assert _job is not None
    seed_trees, dest = _job
    path, name = task
    started = time.perf_counter()
    try:
        seed = seed_trees.tree(path)
    except NoTree as e:
        return 'left out', str(e), time.perf_counter() - started
    except Exception as e:
        return 'left out', f'{type(e).__name__}: {e}', time.perf_counter() - started
    seconds = time.perf_counter() - started
    (dest / 'seeds' / name).write_bytes(seed.data)
    (dest / 'trees' / name).write_bytes(seed.tree)
    return seed.how, seed.note, seconds


def grammar_mutator_writer(rules: Rules) -> Callable[[Derivation], bytes]:
    '''Return the serializer of derivations into tree files of Grammar-Mutator.

    Grammar-Mutator reads the grammar that ``convert.to_grammar_mutator`` emits. It numbers the
    node types by the keys of the grammar, from 1 (0 is a terminal), and the alternatives of a key
    by their cost, as the LimitFuzzer of its grammars/f1_common.py orders them: by the length of
    their shortest expansion, ties broken by comparing the alternatives. A node is its type, the
    number of its alternative, the number of its subnodes and its value, as 32-bit little-endian
    integers and UTF-8 text, followed by its subnodes. Terminal nodes keep the text of the
    derivation, so the separators keep the whitespace of the seed, much as Grammar-Mutator keeps
    the text that its own parser cannot read in terminal nodes. The leaf of a token is a node of the token
    without subnodes, with the text as its value, and with the number of the alternatives of the
    token as the number of its alternative, so that the rules mutation of Grammar-Mutator tries
    every alternative on it.
    '''
    grammar = convert.to_grammar_mutator(rules)
    keys = dict(zip(rules, grammar, strict=True))
    node_types = {key: index + 1 for index, key in enumerate(grammar)}
    order = _limit_fuzzer_order(grammar)

    def node(node_type: int, rule_id: int, subnodes: list[bytes], value: str = '') -> bytes:
        data = value.encode('utf-8', errors='surrogateescape')
        return b''.join(n.to_bytes(4, 'little') for n in (node_type, rule_id, len(subnodes), len(data))) + data + b''.join(subnodes)

    def serialize(derivation: Derivation) -> bytes:
        name, index, children = derivation
        key = keys[name]
        if index is None:
            return node(node_types[key], len(grammar[key]), [], text(derivation))
        subnodes = []
        for symbol, child in zip(rules[name][index], children, strict=True):
            if isinstance(child, tuple):
                subnodes.append(serialize(child))
            elif symbol in grammar:
                # A terminal that looks like a key is spelled out in the grammar.
                subnodes.extend(node(0, 0, [], char) for char in symbol)
            else:
                # The terminals keep their text, the separators the whitespace of the seed.
                subnodes.append(node(0, 0, [], child))
        return node(node_types[key], order[key].index(grammar[key][index]), subnodes)

    return serialize


def grammar_mutator_text(tree: bytes) -> bytes:
    '''Return the text of a tree file of Grammar-Mutator, as its tree_to_buf makes it: the values of
    the nodes without subnodes, in preorder, which is the order of the nodes in the file.'''
    parts = []
    pos = 0
    while pos < len(tree):
        _, _, subnodes, length = (int.from_bytes(tree[pos + 4 * i:pos + 4 * i + 4], 'little') for i in range(4))
        pos += 16
        if not subnodes:
            parts.append(tree[pos:pos + length])
        pos += length
    return b''.join(parts)


def _limit_fuzzer_order(grammar: dict[str, list[list[str]]]) -> dict[str, list[list[str]]]:
    # LimitFuzzer.compute_cost: the cost lists are recomputed until they no longer change, with the
    # cost of a key lowered as soon as an alternative of it gets cheaper.
    key_cost: dict[str, float] = {}
    cost: dict[str, list[tuple[float, list[str]]]] = {}
    changed = True
    while changed:
        changed = False
        new_cost: dict[str, list[tuple[float, list[str]]]] = {}
        for key, alternatives in grammar.items():
            new_cost[key] = []
            for alternative in alternatives:
                alternative_cost: float = 0
                for symbol in alternative:
                    alternative_cost += key_cost.get(symbol, float('inf')) if symbol in grammar else len(symbol)
                    if alternative_cost == float('inf'):
                        break
                if alternative_cost == float('inf'):
                    continue
                key_cost[key] = min(key_cost.get(key, alternative_cost), alternative_cost)
                new_cost[key].append((alternative_cost, alternative))
        if new_cost != cost:
            cost = new_cost
            changed = True
    return {key: [alternative for _, alternative in sorted(alternatives)] for key, alternatives in cost.items()}


def nautilus_writer(rules: Rules, carriers: set[str]) -> Callable[[Derivation], bytes]:
    '''Return the serializer of derivations into Nautilus inputs of LibAFL.

    The rules are numbered in the order in which ``convert.to_nautilus_python`` defines them,
    the order in which Nautilus numbers them when it loads the grammar. The root of a tree is the
    START rule. A node is the number of its rule, or, for the leaf of a token, the number of the
    regular expression rule of the token and its text; the children of a node are the nodes of
    the nonterminals that the format of its rule refers to. The terminals are those of the formats,
    so the tokens are separated as the converted grammar separates them. The tree is a
    NautilusInput serialized as LibAFL serializes its inputs, with postcard: its nodes, the sizes
    of their subtrees and their parents, in preorder.
    '''
    rows = convert.to_nautilus(rules)
    rule_ids: dict[str, list[int]] = {}
    for rule_id, (nonterminal, _) in enumerate(rows):
        rule_ids.setdefault(nonterminal, []).append(rule_id)
    start_id = len(rows)
    carrier_ids = {token: start_id + 1 + index for index, token in enumerate(sorted(carriers & rules.keys()))}
    # The tokenizer of the formats of Nautilus: references to nonterminals and escaped terminals.
    references = {rule_id: re.findall(r'\{([^}\\]+)\}|(?:[^{\\]|\\\{|\\\}|\\)+', fmt) for rule_id, (_, fmt) in enumerate(rows)}

    def serialize(derivation: Derivation) -> bytes:
        nodes: list[bytes] = []
        sizes: list[int] = []
        parents: list[int] = []

        def add(node: bytes, parent: int) -> int:
            nodes.append(node)
            sizes.append(1)
            parents.append(parent)
            return len(nodes) - 1

        def add_derivation(derivation: Derivation, parent: int) -> None:
            name, index, children = derivation
            if index is None:
                add(_varint(1) + _varint(carrier_ids[name]) + _bytes(text(derivation).encode('utf-8', errors='surrogateescape')), parent)
                return
            rule_id = rule_ids[f'R_{name}'][index]
            node = add(_varint(0) + _varint(rule_id), parent)
            subtrees = iter(child for child in children if isinstance(child, tuple))
            for reference in references[rule_id]:
                if reference.startswith('L_'):
                    add(_varint(0) + _varint(rule_ids[reference][0]), node)
                elif reference:
                    add_derivation(next(subtrees), node)
            sizes[node] = len(nodes) - node

        root = add(_varint(0) + _varint(start_id), 0)
        add_derivation(derivation, root)
        sizes[root] = len(nodes)
        return b''.join([
            _varint(len(nodes)), *nodes,
            _varint(len(sizes)), *map(_varint, sizes),
            _varint(len(parents)), *map(_varint, parents),
        ])

    return serialize


def nautilus_text(rules: Rules, carriers: set[str]) -> Callable[[bytes], bytes]:
    '''Return the unparser of the Nautilus inputs that :func:`nautilus_writer` serializes, as LibAFL
    unparses them: a node of a rule writes the terminals of the format of the rule and the nodes that
    follow it in preorder for its nonterminals, and a node of a regular expression rule its text. The
    formats are split and unescaped as Nautilus splits them.'''
    formats = [fmt for _, fmt in convert.to_nautilus(rules)]
    formats.append('{R_' + next(iter(rules)) + '}')
    tokenizer = re.compile(rb'(\{[^}\\]+\})|((?:[^{\\]|\\\{|\\\}|\\)+)', re.DOTALL)
    # A terminal is its bytes, a nonterminal None.
    children = [
        [None if match[1] else _nautilus_unescape(match[2]) for match in tokenizer.finditer(fmt.encode('utf-8'))]
        for fmt in formats
    ]
    regex_ids = range(len(formats), len(formats) + len(carriers & rules.keys()))

    def unparse(data: bytes) -> bytes:
        pos = 0

        def varint() -> int:
            nonlocal pos
            n = shift = 0
            while True:
                byte = data[pos]
                pos += 1
                n |= (byte & 0x7f) << shift
                shift += 7
                if not byte & 0x80:
                    return n

        nodes: list[tuple[int, bytes | None]] = []
        for _ in range(varint()):
            custom = varint()
            rule_id = varint()
            if custom:
                length = varint()
                nodes.append((rule_id, data[pos:pos + length]))
                pos += length
            else:
                nodes.append((rule_id, None))
        out = []
        index = 0
        stack: list[bytes | None] = [None]
        while stack:
            item = stack.pop()
            if item is not None:
                out.append(item)
                continue
            rule_id, text = nodes[index]
            index += 1
            if rule_id in regex_ids:
                assert text is not None
                out.append(text)
            else:
                stack.extend(reversed(children[rule_id]))
        return b''.join(out)

    return unparse


def _nautilus_unescape(data: bytes) -> bytes:
    # Rule::unescape of Nautilus: \{ and \} become braces, the last byte is never an escape.
    out = bytearray()
    i = 0
    while i < len(data) - 1:
        if data[i] == 0x5c and data[i + 1] in b'{}':
            out.append(data[i + 1])
            i += 1
        else:
            out.append(data[i])
        i += 1
    if i < len(data):
        out.append(data[-1])
    return bytes(out)


def _varint(n: int) -> bytes:
    data = bytearray()
    while True:
        byte, n = n & 0x7f, n >> 7
        data.append(byte | 0x80 if n else byte)
        if not n:
            return bytes(data)


def _bytes(data: bytes) -> bytes:
    return _varint(len(data)) + data
