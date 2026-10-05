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

// The generation variant of XMLParser.g4. The lexer skips the whitespace inside tags, so
// a generator would glue names and attributes together; this variant spells out the
// whitespace (S) that separates them, and the processing instructions have no data (the
// lexer reads the data and the close of an instruction as one token, PI, whose generation
// would produce illegal characters). The XML declaration has the fixed pseudo-attributes
// that XML allows there (the version first, and the encoding of the generated UTF-8 text),
// and the document type declaration, which the lexer keeps as one token, names the root
// element without an internal subset. It is meant for generation only: parsing with it
// fails on the skipped whitespace.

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
    : XMLDeclOpen versionInfo encodingDecl? sdDecl? SPECIAL_CLOSE
    ;

versionInfo
    : 'version' EQUALS '"1.0"'
    ;

encodingDecl
    : S 'encoding' EQUALS '"UTF-8"'
    ;

sdDecl
    : S 'standalone' EQUALS ('"yes"' | '"no"')
    ;

content
    : (chardata | element | reference | CDATA | pi | COMMENT)*
    ;

element
    : OPEN Name (S attribute)* S? CLOSE content OPEN SLASH Name CLOSE
    | OPEN Name (S attribute)* S? SLASH_CLOSE
    ;

reference
    : EntityRef
    | CharRef
    ;

attribute
    : Name EQUALS STRING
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
    ;
