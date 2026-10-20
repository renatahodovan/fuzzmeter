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
        return dynamic_cast<const UnlexerRule*>(node) || !node->name.empty();
    };

    // The statements of a program and of a block, and the elements of a class, start a new line, except the first
    // one: a class field and a statement without a semicolon end there.
    std::unordered_set<const Rule*> line_starts;
    auto mark_lines = [&](const auto& self, const Rule* node, const char* only, bool& first) -> void {
        if (auto* parent = dynamic_cast<const ParentRule*>(node)) {
            for (auto* child : parent->children) {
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
        const std::string owner_name = owner ? owner->name : "";

        // The tokens of a template cannot be separated, the whitespace would be their text.
        bool glued = previous && (previous->name == "TemplateStringAtom" || token->name == "TemplateStringAtom" ||
                                  token->src == "${");
        if (owner_name == "singleExpression_MultiplicativeExpression") {
            separator = " ";
        }
        if (glued) {
            separator.clear();
        } else if (separator.empty() && previous &&
                   merging.contains(std::string{char_class(previous->src.back()), char_class(token->src.front())})) {
            separator = " ";
        }
        src += separator + token->src;

        separator.clear();
        if ((owner_name == "expressionSequence" && token->src == ",") ||
            (owner_name == "variableStatement" && token->src == "var") ||
            owner_name == "singleExpression_MultiplicativeExpression") {
            separator = " ";
        }
        previous = token;
    };

    auto walk = [&](const auto& self, const Rule* node) -> void {
        if (line_starts.contains(node)) {
            separator = "\n";
        }
        if (auto* token = dynamic_cast<const UnlexerRule*>(node)) {
            write(token);
        } else if (auto* parent = dynamic_cast<const ParentRule*>(node)) {
            if (parent->name == "sourceElements" || parent->name == "statementList" || parent->name == "classTail") {
                bool first = true;
                mark_lines(mark_lines, parent, parent->name == "classTail" ? "classElement" : nullptr, first);
            }
            const size_t length = src.size();
            for (auto* child : parent->children) {
                self(self, child);
            }
            // A statement that ends without a semicolon (in a seed) ends at a line break, also where no new statement
            // follows, as before the while of a do statement.
            if (parent->name == "eos" && src.size() == length) {
                separator = "\n";
            }
        }
    };

    walk(walk, root);
    return src;
}

#endif // GRAMMARINATOR_EXAMPLES_FUZZER_JERRYSCRIPTSERIALIZER_HPP
