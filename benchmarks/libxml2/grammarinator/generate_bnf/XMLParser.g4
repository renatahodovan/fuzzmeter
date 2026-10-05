/*
 [The "BSD licence"]
 Copyright (c) 2013 Terence Parr
 All rights reserved.

 Redistribution and use in source and binary forms, with or without
 modification, are permitted provided that the following conditions
 are met:
 1. Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.
 2. Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in the
    documentation and/or other materials provided with the distribution.
 3. The name of the author may not be used to endorse or promote products
    derived from this software without specific prior written permission.

 THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
 IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
 IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
 INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
 NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/

/** XML parser derived from ANTLR v4 ref guide book example */

// $antlr-format alignTrailingComments true, columnLimit 150, minEmptyLines 1, maxEmptyLinesToKeep 1, reflowComments false, useTab false
// $antlr-format allowShortRulesOnASingleLine false, allowShortBlocksOnASingleLine true, alignSemicolons hanging, alignColons hanging

parser grammar XMLParser;

// The variant of generate/XMLParser.g4 that the BNF-based fuzzers generate from. They start
// from a seed only as a derivation of their grammar (see fuzzers/bnf/seed_trees.py), so this
// variant also derives the seeds that the generation grammar does not, with what never makes a
// document ill-formed: the optional whitespace of the parser grammar inside tags and in the XML
// declaration, both quotes of the pseudo-attributes, the encodings of the seeds that decode any
// byte (and UTF-8 in lower case), and the data of processing instructions (PI, whose sampled
// strings are printable). Of the 486 seeds that the parser grammar parses, it derives 381, the
// generation grammar 312. The rest have a document type declaration with an internal subset or
// an external identifier, which the lexer keeps as one token (DOCTYPE): the strings sampled from
// it are rarely a well-formed declaration, and a broken one loses the whole document.

options {
    tokenVocab = XMLLexer;
}

document
    : BOM? prolog element misc* EOF
    ;

prolog
    : xmlDecl? misc* (doctype misc*)?
    ;

/** XMLDeclOpen consumes the required whitespace after the target. */
xmlDecl
    : XMLDeclOpen S? versionInfo encodingDecl? sdDecl? S? SPECIAL_CLOSE
    ;

versionInfo
    : 'version' S? EQUALS S? ('"1.0"' | '\'1.0\'')
    ;

encodingDecl
    : S 'encoding' S? EQUALS S? (
        '"UTF-8"' | '\'UTF-8\'' | '"utf-8"' | '\'utf-8\''
        | '"ISO-8859-1"' | '\'ISO-8859-1\'' | '"iso-8859-1"' | '\'iso-8859-1\''
        | '"ISO-8859-5"' | '\'ISO-8859-5\''
    )
    ;

sdDecl
    : S 'standalone' S? EQUALS S? ('"yes"' | '"no"' | '\'yes\'' | '\'no\'')
    ;

content
    : (chardata | element | reference | CDATA | pi | COMMENT)*
    ;

element
    : OPEN Name (S attribute)* S? CLOSE content OPEN SLASH Name S? CLOSE
    | OPEN Name (S attribute)* S? SLASH_CLOSE
    ;

reference
    : EntityRef
    | CharRef
    ;

attribute
    : Name S? EQUALS S? STRING
    ;

/** ``All text that is not markup constitutes the character data of
 *  the document.''
 */
chardata
    : TEXT
    | SEA_WS
    ;

misc
    : COMMENT
    | pi
    | SEA_WS
    ;

doctype
    : '<!DOCTYPE' S Name S? CLOSE
    ;

pi
    : SPECIAL_OPEN S SPECIAL_CLOSE
    | SPECIAL_OPEN PI
    ;
