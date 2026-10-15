# Copyright (c) 2026 Renata Hodovan, Akos Kiss.
#
# Licensed under the BSD 3-Clause License
# <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
# This file may not be copied, modified, or distributed except
# according to those terms.

'''Check that XML seeds parse and survive the benchmark's BNF conversion.'''

from __future__ import annotations

import importlib.util
import shutil
import tempfile
import unittest

from pathlib import Path

from fuzzers.bnf import convert, seed_trees


GRAMMAR_DIR = Path(__file__).resolve().parents[1] / 'benchmarks' / 'libxml2' / 'grammarinator'
XML_GRAMMARS = [str(GRAMMAR_DIR / name) for name in ('XMLLexer.g4', 'XMLParser.g4')]


class XmlGrammarTest(unittest.TestCase):
    '''Exercise the XML parser and BNF converter with syntax seen in libxml2 seeds.'''

    @unittest.skipUnless(shutil.which('java') and Path(seed_trees.ANTLR_JAR).is_file(),
                         'needs Java and the ANTLR tool')
    @unittest.skipUnless(importlib.util.find_spec('grammarinator'), 'grammarinator is not installed')
    def test_accepted_xml_roundtrips_through_bnf(self) -> None:
        '''Whitespace in tags and declarations must have derivations and survive decoding.'''
        samples = (
            '<?xml version="1.0" encoding="UTF-8"?><root a="b" x = "y" />',
            '<root a="b" >hello <x/>world</root>',
            '<!DOCTYPE root [<!ELEMENT root ANY>]><root/>',
            '<?xml version="1.0" encoding="UTF-8"?>\n<!-- note -->\n'
            '<!DOCTYPE root [<!ELEMENT root ANY>]><root a="b"/>',
            '<?xml version="1.0" standalone="yes" ?><root/>',
        )
        raw = convert.from_antlr(XML_GRAMMARS, 'document', spaces=False)
        rules = convert.tokenize(raw, convert.TOKENS)
        converter = seed_trees.Converter(rules, convert.open_tokens(raw), None)
        with tempfile.TemporaryDirectory() as root:
            directory = Path(root)
            lexer, parser = seed_trees.load_parser(XML_GRAMMARS, directory)
            for index, sample in enumerate(samples):
                with self.subTest(sample=sample):
                    path = directory / f'{index}.xml'
                    path.write_text(sample, encoding='utf-8')
                    tree, _, _ = seed_trees.parse(path, lexer, parser, 'document')
                    self.assertIsNotNone(tree)
                    self.assertEqual(seed_trees.text(converter.convert(tree)), sample)


if __name__ == '__main__':
    unittest.main()
