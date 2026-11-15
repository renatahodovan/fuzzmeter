'''Compile the Ruby serializer of the mruby benchmark and verify where it ends lines.'''

from __future__ import annotations

import shutil
import subprocess
import tempfile
import unittest

from pathlib import Path

SERIALIZER_DIR = Path(__file__).resolve().parents[1] / 'benchmarks/mruby/grammarinator'


@unittest.skipUnless(shutil.which('c++'), 'needs a C++ compiler')
class RubySerializerTest(unittest.TestCase):
    def test_comments_and_heredocs_end_their_line(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            rule_header = root / 'grammarinator/runtime/Rule.hpp'
            rule_header.parent.mkdir(parents=True)
            rule_header.write_text('''
#include <string>
#include <vector>
namespace grammarinator::runtime {
struct ParentRule;
struct Rule {
    enum RuleType { UnlexerRuleType, UnparserRuleType };
    Rule(RuleType type, std::string name) : type(type), name(std::move(name)) {}
    virtual ~Rule() = default;
    RuleType type;
    std::string name;
    ParentRule* parent = nullptr;
};
struct UnlexerRule : Rule {
    UnlexerRule(std::string name, std::string src)
        : Rule(UnlexerRuleType, std::move(name)), src(std::move(src)) {}
    std::string src;
};
struct ParentRule : Rule {
    ParentRule(std::string name, std::vector<Rule*> children)
        : Rule(UnparserRuleType, std::move(name)), children(std::move(children)) {
        for (auto* child : this->children) child->parent = this;
    }
    std::vector<Rule*> children;
};
}
''')
            source = root / 'check.cpp'
            source.write_text('''
#include "RubySerializer.hpp"
#include <cassert>
using grammarinator::runtime::ParentRule;
using grammarinator::runtime::UnlexerRule;
int main() {
    // A newline token that ends with a comment ends its line, one without a comment does not.
    UnlexerRule a{"IDENTIFIER", "a"};
    UnlexerRule commented{"NL", "\\n  # note"};
    UnlexerRule b{"IDENTIFIER", "b"};
    UnlexerRule plain{"NL", "\\n# note\\n  "};
    UnlexerRule c{"IDENTIFIER", "c"};
    ParentRule body{"definitionBody", {&a, &commented, &b, &plain, &c}};
    assert(RubySerializer(&body) == "a\\n  # note\\nb\\n# note\\n  c");

    // A heredoc that the generator wrote whole ends its line; the opener of a parsed heredoc, whose body is in the
    // newline token after it, does not.
    UnlexerRule whole{"HEREDOC", "<<'EOS'\\ntext\\nEOS"};
    UnlexerRule dot{"DOT", "."};
    UnlexerRule size{"IDENTIFIER", "size"};
    ParentRule generated{"expression", {&whole, &dot, &size}};
    assert(RubySerializer(&generated) == "<<'EOS'\\ntext\\nEOS\\n.size");
    UnlexerRule opener{"HEREDOC", "<<EOS"};
    UnlexerRule second_dot{"DOT", "."};
    UnlexerRule second_size{"IDENTIFIER", "size"};
    ParentRule parsed{"expression", {&opener, &second_dot, &second_size}};
    assert(RubySerializer(&parsed) == "<<EOS.size");
}
''')
            binary = root / 'check'
            subprocess.run(
                ['c++', '-std=c++20', '-I', str(root), '-I', str(SERIALIZER_DIR),
                 str(source), '-o', str(binary)],
                check=True, capture_output=True, text=True,
            )
            result = subprocess.run([str(binary)], capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == '__main__':
    unittest.main()
