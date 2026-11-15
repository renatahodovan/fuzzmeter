// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

// Serialize XML trees without separating markup from its delimiters or text.

#ifndef FUZZMETER_LIBXML2_GRAMMARINATOR_XMLSERIALIZER_HPP
#define FUZZMETER_LIBXML2_GRAMMARINATOR_XMLSERIALIZER_HPP

#include "grammarinator/runtime/Rule.hpp"

#include <cctype>
#include <string>

inline std::string XmlSerializer(const grammarinator::runtime::Rule* root) {
    using grammarinator::runtime::ParentRule;
    using grammarinator::runtime::Rule;
    using grammarinator::runtime::UnlexerRule;

    static const std::string attribute = "attribute";  // Compares faster with a name than a literal.
    std::string source;
    auto walk = [&](const auto& self, const grammarinator::runtime::Rule* node) -> void {
        if (node->type == Rule::UnlexerRuleType) {
            auto* token = static_cast<const UnlexerRule*>(node);
            if (!token->src.empty() && token->src != "<EOF>") {
                source += token->src;
            }
        } else {
            if (node->name == attribute &&
                !source.empty() && !std::isspace(static_cast<unsigned char>(source.back()))) {
                source += ' ';
            }
            for (auto* child : static_cast<const ParentRule*>(node)->children) {
                self(self, child);
            }
        }
    };

    walk(walk, root);
    return source;
}

#endif // FUZZMETER_LIBXML2_GRAMMARINATOR_XMLSERIALIZER_HPP
