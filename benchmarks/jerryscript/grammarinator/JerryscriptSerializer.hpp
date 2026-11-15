// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

#ifndef GRAMMARINATOR_EXAMPLES_FUZZER_JERRYSCRIPTSERIALIZER_HPP
#define GRAMMARINATOR_EXAMPLES_FUZZER_JERRYSCRIPTSERIALIZER_HPP

#include "grammarinator/runtime/Rule.hpp"

#include <string>
#include <unordered_set>
#include <vector>

using namespace grammarinator;
using namespace grammarinator::runtime;

// Writes the tokens with the whitespace that the separator rules learned from the JavaScript corpus
// (js-separators-new-v2.grsep) put between them: nothing, except where two tokens would merge, a newline between
// the statements and between the elements of a class, and a space in a few places. The rules are spelled out here,
// the serializer does not read them.
inline std::string JerryscriptSerializer(const Rule* root) {
    // Two tokens merge if the last character of the left one and the first character of the right one are these,
    // where w is a character of an identifier other than a digit (a letter, $, _, the \ of an escape or a non-ASCII
    // character), and d is a digit.
    static const std::unordered_set<std::string> merging = {
        "!=", "#w", "%=", "&&", "&=", "**", "*=", "++", "+=", "--", "-=", "..", ".d", "/=", "/w", "<<", "<=",
        "==", "=>", ">=", ">>", "?.", "?=", "??", "^=", "d.", "dd", "dw", "w*", "wd", "ww", "|=", "||",
    };
    // The rule names that the serializer looks for: a name compares faster with a string than with a literal.
    static const std::string none, class_tail = "classTail", eos = "eos", expression_sequence = "expressionSequence",
        multiplicative_expression = "singleExpression_MultiplicativeExpression", source_elements = "sourceElements",
        statement_list = "statementList", template_string_atom = "TemplateStringAtom",
        variable_statement = "variableStatement";

    auto char_class = [](char c) {
        unsigned char u = static_cast<unsigned char>(c);
        if (u >= '0' && u <= '9') {
            return 'd';
        }
        return (u >= 'a' && u <= 'z') || (u >= 'A' && u <= 'Z') || u == '_' || u == '$' || u == '\\' || u >= 0x80
                   ? 'w'
                   : c;
    };

    // The trees have nodes without a name for the alternations and quantifiers in the rules.
    auto named = [](const Rule* node) {
        return node->type == Rule::UnlexerRuleType || !node->name.empty();
    };

    // The statements of a program and of a block, and the elements of a class, start a new line, except the first
    // one: a class field and a statement without a semicolon end there.
    std::unordered_set<const Rule*> line_starts;
    auto mark_lines = [&](const auto& self, const Rule* node, const char* only, bool& first) -> void {
        if (node->type != Rule::UnlexerRuleType) {
            for (auto* child : static_cast<const ParentRule*>(node)->children) {
                if (!named(child)) {
                    self(self, child, only, first);
                } else if (!only || child->name == only) {
                    if (!first) {
                        line_starts.insert(child);
                    }
                    first = false;
                }
            }
        }
    };

    std::string src;
    std::string separator;  // What the next token has to be preceded by, because of a rule.
    const UnlexerRule* previous = nullptr;

    auto write = [&](const UnlexerRule* token) {
        if (token->src.empty() || token->src == "<EOF>") {
            return;
        }
        const Rule* owner = token->parent;
        while (owner && owner->name.empty()) {
            owner = owner->parent;
        }
        const std::string& owner_name = owner ? owner->name : none;

        // The tokens of a template cannot be separated, the whitespace would be their text.
        bool glued = previous && (previous->name == template_string_atom || token->name == template_string_atom ||
                                  token->src == "${");
        if (owner_name == multiplicative_expression) {
            separator = " ";
        }
        if (glued) {
            separator.clear();
        } else if (separator.empty() && previous &&
                   merging.contains(std::string{char_class(previous->src.back()), char_class(token->src.front())})) {
            separator = " ";
        }
        src += separator;
        src += token->src;

        separator.clear();
        if ((owner_name == expression_sequence && token->src == ",") ||
            (owner_name == variable_statement && token->src == "var") || owner_name == multiplicative_expression) {
            separator = " ";
        }
        previous = token;
    };

    auto walk = [&](const auto& self, const Rule* node) -> void {
        if (line_starts.contains(node)) {
            separator = "\n";
        }
        if (node->type == Rule::UnlexerRuleType) {
            write(static_cast<const UnlexerRule*>(node));
        } else {
            auto* parent = static_cast<const ParentRule*>(node);
            if (parent->name == source_elements || parent->name == statement_list || parent->name == class_tail) {
                bool first = true;
                mark_lines(mark_lines, parent, parent->name == class_tail ? "classElement" : nullptr, first);
            }
            const size_t length = src.size();
            for (auto* child : parent->children) {
                self(self, child);
            }
            // A statement that ends without a semicolon (in a seed) ends at a line break, also where no new statement
            // follows, as before the while of a do statement.
            if (parent->name == eos && src.size() == length) {
                separator = "\n";
            }
        }
    };

    walk(walk, root);
    return src;
}

#endif // GRAMMARINATOR_EXAMPLES_FUZZER_JERRYSCRIPTSERIALIZER_HPP
