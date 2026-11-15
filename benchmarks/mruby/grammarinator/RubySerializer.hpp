// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

// Serialize Ruby trees with a space between the tokens, except where Ruby reads the space differently: a call, an
// index, a scope or a method name is not separated from the token before it, a unary operator from the token after
// it (but not before an `=`, as in `* = 1`), and nothing is put around the newlines. A newline token that ends with a
// comment and a heredoc that the generator wrote whole, with its body and terminator, end their line, so that the
// next token is neither commented out nor written after the terminator.

#ifndef FUZZMETER_MRUBY_GRAMMARINATOR_RUBYSERIALIZER_HPP
#define FUZZMETER_MRUBY_GRAMMARINATOR_RUBYSERIALIZER_HPP

#include "grammarinator/runtime/Rule.hpp"

#include <string>
#include <unordered_set>

inline std::string RubySerializer(const grammarinator::runtime::Rule* root) {
    using grammarinator::runtime::ParentRule;
    using grammarinator::runtime::Rule;
    using grammarinator::runtime::UnlexerRule;

    static const std::unordered_set<std::string> glue_before = {
        "COMMA", "RPAREN", "RBRACK", "SEMICOLON", "LPAREN", "LBRACK", "DOT", "SAFE_DOT", "COLON2", "AT"
    };
    static const std::unordered_set<std::string> glue_after = {
        "LPAREN", "CMD_LPAREN", "LBRACK", "CMD_LBRACK", "DOT", "SAFE_DOT", "COLON2", "CMD_MINUS", "CMD_PLUS",
        "CMD_STAR", "CMD_DSTAR", "CMD_AMP", "CMD_COLON2", "CMD_DOT2", "CMD_DOT3", "!", "~"
    };
    // The names that the serializer looks for: a name compares faster with a string than with a literal.
    static const std::string none, assign = "=", def = "DEF", heredoc = "HEREDOC", invalid = "<INVALID>",
        method_name = "methodName", nl = "NL", operator_method = "operatorMethod";

    std::string source;
    const std::string* previous = &none;
    const ParentRule* previous_owner = nullptr;
    auto walk = [&](const auto& self, const grammarinator::runtime::Rule* node) -> void {
        if (node->type == Rule::UnlexerRuleType) {
            auto* token = static_cast<const UnlexerRule*>(node);
            if (token->src.empty() || token->src == "<EOF>") {
                return;
            }
            const std::string& name = token->name;
            const std::string& key = name.empty() || name == invalid || name.rfind("T__", 0) == 0 ? token->src : name;
            const ParentRule* owner = token->parent;
            while (owner && owner->name.empty()) {
                owner = owner->parent;
            }
            bool glue = source.empty() || key == nl || *previous == nl ||
                        (glue_after.contains(*previous) && key != assign) ||
                        (glue_before.contains(key) && *previous != def) ||
                        (owner && owner->name == operator_method && owner == previous_owner) ||
                        (owner && owner->name == method_name && key == assign);
            if (!glue) {
                source += ' ';
            }
            source += token->src;
            if ((key == nl && token->src.find('#', token->src.rfind('\n')) != std::string::npos) ||
                (key == heredoc && token->src.find('\n') != std::string::npos && token->src.back() != '\n')) {
                source += '\n';
            }
            previous = &key;
            previous_owner = owner;
        } else {
            for (auto* child : static_cast<const ParentRule*>(node)->children) {
                self(self, child);
            }
        }
    };

    walk(walk, root);
    return source;
}

#endif // FUZZMETER_MRUBY_GRAMMARINATOR_RUBYSERIALIZER_HPP
