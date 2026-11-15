'''Compile the JerryScript serializer and verify its separators.'''

from __future__ import annotations

import shutil
import subprocess
import tempfile
import unittest

from pathlib import Path

SERIALIZER_DIR = Path(__file__).resolve().parents[1] / 'benchmarks/jerryscript/grammarinator'


@unittest.skipUnless(shutil.which('c++'), 'needs a C++ compiler')
class JerryscriptSerializerTest(unittest.TestCase):
    def test_glue_context_and_edge_separators(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            rule_header = root / 'grammarinator/runtime/Rule.hpp'
            rule_header.parent.mkdir(parents=True)
            rule_header.write_text('''
#include <string>
#include <vector>
namespace grammarinator::runtime {
struct Rule {
    enum RuleType { UnlexerRuleType, UnparserRuleType };
    Rule(RuleType type, std::string name) : type(type), name(std::move(name)) {}
    virtual ~Rule() = default;
    RuleType type;
    std::string name;
    Rule* parent = nullptr;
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
#include "JerryscriptSerializer.hpp"
#include <cassert>
int main() {
    // A context with a left and a right: var x=a * b; (the product has spaces around its operator, the declaration
    // has none around the assignment).
    UnlexerRule var{"Var", "var"};
    UnlexerRule x{"Identifier", "x"};
    UnlexerRule assign{"Assign", "="};
    UnlexerRule a{"Identifier", "a"};
    UnlexerRule times{"Multiply", "*"};
    UnlexerRule b{"Identifier", "b"};
    UnlexerRule semicolon{"SemiColon", ";"};
    ParentRule left{"singleExpression", {&a}};
    ParentRule right{"singleExpression", {&b}};
    ParentRule product{"singleExpression_MultiplicativeExpression", {&left, &times, &right}};
    ParentRule value{"singleExpression", {&product}};
    ParentRule declaration{"variableDeclaration", {&x, &assign, &value}};
    ParentRule eos{"eos", {&semicolon}};
    ParentRule statement{"variableStatement", {&var, &declaration, &eos}};
    assert(JerryscriptSerializer(&statement) == "var x=a * b;");

    // A context without them: a newline between the statements of a program.
    UnlexerRule c{"Identifier", "c"};
    UnlexerRule second_semicolon{"SemiColon", ";"};
    ParentRule first_element{"sourceElement", {&statement}};
    ParentRule call{"expressionStatement", {&c, &second_semicolon}};
    ParentRule second_element{"sourceElement", {&call}};
    ParentRule program{"sourceElements", {&first_element, &second_element}};
    assert(JerryscriptSerializer(&program) == "var x=a * b;\\nc;");

    // The comma of an expression list is followed by a space, the signs are kept from fusing, and a number from taking
    // the dot after it.
    UnlexerRule comma{"Comma", ","};
    UnlexerRule plus{"Plus", "+"};
    UnlexerRule second_plus{"Plus", "+"};
    UnlexerRule number{"DecimalLiteral", "1"};
    UnlexerRule dot{"Dot", "."};
    UnlexerRule member{"Identifier", "m"};
    UnlexerRule open_paren{"OpenParen", "("};
    ParentRule first{"singleExpression", {&a}};
    ParentRule signs{"singleExpression", {&plus, &second_plus, &b}};
    ParentRule number_member{"singleExpression", {&number, &dot, &member}};
    ParentRule list{"expressionSequence", {&first, &comma, &signs, &comma, &number_member}};
    assert(JerryscriptSerializer(&list) == "a, +" " +b, 1 .m");

    // Tokens without a rule that applies stay together, tokens of words are kept apart.
    UnlexerRule typeof_{"Typeof", "typeof"};
    UnlexerRule in{"In", "in"};
    ParentRule typeof_call{"singleExpression", {&typeof_, &open_paren}};
    ParentRule in_expression{"singleExpression", {&a, &in, &b}};
    assert(JerryscriptSerializer(&typeof_call) == "typeof(");
    assert(JerryscriptSerializer(&in_expression) == "a in b");

    // The statements of a block start new lines, the first one does not.
    UnlexerRule open_brace{"OpenBrace", "{"};
    UnlexerRule close_brace{"CloseBrace", "}"};
    UnlexerRule d{"Identifier", "d"};
    UnlexerRule e{"Identifier", "e"};
    UnlexerRule third_semicolon{"SemiColon", ";"};
    UnlexerRule fourth_semicolon{"SemiColon", ";"};
    ParentRule first_call{"expressionStatement", {&d, &third_semicolon}};
    ParentRule second_call{"expressionStatement", {&e, &fourth_semicolon}};
    ParentRule first_statement{"statement", {&first_call}};
    ParentRule second_statement{"statement", {&second_call}};
    ParentRule statements{"statementList", {&first_statement, &second_statement}};
    ParentRule block{"block", {&open_brace, &statements, &close_brace}};
    assert(JerryscriptSerializer(&block) == "{d;\\ne;}");

    // The tokens of a template are glued even when they would merge.
    UnlexerRule tick{"BackTick", "`"};
    UnlexerRule atom{"TemplateStringAtom", "x"};
    UnlexerRule second_atom{"TemplateStringAtom", "y"};
    UnlexerRule start{"TemplateStringStartExpression", "${"};
    UnlexerRule close{"TemplateCloseBrace", "}"};
    UnlexerRule second_tick{"BackTick", "`"};
    ParentRule first_atom{"templateStringAtom", {&atom}};
    ParentRule other_atom{"templateStringAtom", {&second_atom}};
    ParentRule expression{"templateStringAtom", {&start, &first, &close}};
    ParentRule literal{"templateStringLiteral", {&tick, &first_atom, &other_atom, &expression, &second_tick}};
    assert(JerryscriptSerializer(&literal) == "`xy${a}`");

    // A $ and the backslash of an escape are characters of an identifier, kept apart from a word before them.
    UnlexerRule function{"Function_", "function"};
    UnlexerRule dollar{"Identifier", "$"};
    UnlexerRule escaped{"Identifier", "\\u0061"};
    ParentRule dollar_name{"functionDeclaration", {&function, &dollar}};
    ParentRule escaped_name{"functionDeclaration", {&function, &escaped}};
    assert(JerryscriptSerializer(&dollar_name) == "function $");
    assert(JerryscriptSerializer(&escaped_name) == "function \\u0061");

    // The elements of a class start new lines, the first one does not, so that a field ends before the next element.
    UnlexerRule one{"DecimalLiteral", "1"};
    UnlexerRule second_open_brace{"OpenBrace", "{"};
    UnlexerRule second_close_brace{"CloseBrace", "}"};
    ParentRule initializer{"initializer", {&assign, &one}};
    ParentRule field{"fieldDefinition", {&a, &initializer}};
    ParentRule other_field{"fieldDefinition", {&b}};
    ParentRule first_class_element{"classElement", {&field}};
    ParentRule second_class_element{"classElement", {&other_field}};
    ParentRule class_elements{"", {&first_class_element, &second_class_element}};
    ParentRule class_tail{"classTail", {&second_open_brace, &class_elements, &second_close_brace}};
    assert(JerryscriptSerializer(&class_tail) == "{a=1\\nb}");

    // A statement whose eos has no token, which a seed ended with a line break, ends with a line break, also before
    // the while of a do statement.
    UnlexerRule do_{"Do", "do"};
    UnlexerRule plus_plus{"PlusPlus", "++"};
    UnlexerRule while_{"While", "while"};
    UnlexerRule second_open_paren{"OpenParen", "("};
    UnlexerRule close_paren{"CloseParen", ")"};
    ParentRule empty_eos{"eos", {}};
    ParentRule increment{"singleExpression", {&d, &plus_plus}};
    ParentRule increment_statement{"expressionStatement", {&increment, &empty_eos}};
    ParentRule do_statement{"iterationStatement_DoStatement", {&do_, &increment_statement, &while_, &second_open_paren, &e, &close_paren}};
    assert(JerryscriptSerializer(&do_statement) == "do d++\\nwhile(e)");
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
