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

/*
 * The grammar ../generate/XMLParser.g4 (with the lexer grammar ../XMLLexer.g4) for Gramatron, but
 * with every known element empty: Gramatron's automaton keeps every end tag still to come in its
 * state, and the known elements with content, nested in each other, made it too large to build even
 * at the stack limit 3 (56 MB with 18 of the 58 of them), while empty ones cost little. The
 * elements of any name still nest. Every terminal of it is on a transition of the automaton at the
 * stack limit 9 (65 MB); at 7 (25 MB), the deepest parts of the markup declarations (#FIXED
 * defaults, parameter entity declarations, nested content particles) are not.
 *
 * gramatron.json is this grammar converted by fuzzers/bnf/convert.py into the input format of
 * Gramatron's preprocessor.
 */

parser grammar XMLParser;

options {
    tokenVocab = XMLLexer;
}

document
    : BOM? prolog element misc* EOF
    ;

prolog
    : xmlDecl? misc* (doctypedecl misc*)?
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
    | knownElement
    ;

attributes
    : (S attribute)* S?
    ;

knownElement
    : '<a' attributes '/>'
    | '<b' attributes '/>'
    | '<root' attributes '/>'
    | '<xs:schema' attributes '/>'
    | '<xs:element' attributes '/>'
    | '<xs:attribute' attributes '/>'
    | '<xs:complexType' attributes '/>'
    | '<xs:simpleType' attributes '/>'
    | '<xs:sequence' attributes '/>'
    | '<xs:choice' attributes '/>'
    | '<xs:all' attributes '/>'
    | '<xs:group' attributes '/>'
    | '<xs:attributeGroup' attributes '/>'
    | '<xs:any' attributes '/>'
    | '<xs:anyAttribute' attributes '/>'
    | '<xs:restriction' attributes '/>'
    | '<xs:extension' attributes '/>'
    | '<xs:simpleContent' attributes '/>'
    | '<xs:complexContent' attributes '/>'
    | '<xs:enumeration' attributes '/>'
    | '<xs:pattern' attributes '/>'
    | '<xs:minLength' attributes '/>'
    | '<xs:maxLength' attributes '/>'
    | '<xs:minInclusive' attributes '/>'
    | '<xs:maxInclusive' attributes '/>'
    | '<xs:list' attributes '/>'
    | '<xs:union' attributes '/>'
    | '<xs:key' attributes '/>'
    | '<xs:keyref' attributes '/>'
    | '<xs:unique' attributes '/>'
    | '<xs:selector' attributes '/>'
    | '<xs:field' attributes '/>'
    | '<xs:annotation' attributes '/>'
    | '<xs:documentation' attributes '/>'
    | '<grammar' attributes '/>'
    | '<start' attributes '/>'
    | '<define' attributes '/>'
    | '<ref' attributes '/>'
    | '<element' attributes '/>'
    | '<attribute' attributes '/>'
    | '<group' attributes '/>'
    | '<interleave' attributes '/>'
    | '<choice' attributes '/>'
    | '<optional' attributes '/>'
    | '<zeroOrMore' attributes '/>'
    | '<oneOrMore' attributes '/>'
    | '<list' attributes '/>'
    | '<mixed' attributes '/>'
    | '<empty' attributes '/>'
    | '<text' attributes '/>'
    | '<data' attributes '/>'
    | '<value' attributes '/>'
    | '<param' attributes '/>'
    | '<except' attributes '/>'
    | '<anyName' attributes '/>'
    | '<nsName' attributes '/>'
    | '<xi:include' attributes '/>'
    | '<xi:fallback' attributes '/>'
    ;

reference
    : EntityRef
    | CharRef
    ;

attribute
    : Name S? EQUALS S? STRING
    | nsDeclaration
    ;

nsDeclaration
    : 'xmlns:xs="http://www.w3.org/2001/XMLSchema"'
    | 'xmlns="http://www.w3.org/2001/XMLSchema"'
    | 'xmlns="http://relaxng.org/ns/structure/1.0"'
    | 'xmlns:xi="http://www.w3.org/2001/XInclude"'
    | 'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"'
    | 'datatypeLibrary="http://www.w3.org/2001/XMLSchema-datatypes"'
    | 'xmlns:a="urn:a"'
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


pi
    : SPECIAL_OPEN S SPECIAL_CLOSE
    | SPECIAL_OPEN PI
    ;

doctypedecl
    : DOCTYPE S Name (S externalID)? S? (SUBSET_OPEN intSubset SUBSET_CLOSE S?)? CLOSE
    ;

externalID
    : 'SYSTEM' S STRING
    | 'PUBLIC' S STRING S STRING
    ;

intSubset
    : (markupdecl | PEReference | S)*
    ;

markupdecl
    : elementdecl
    | attlistDecl
    | entityDecl
    | notationDecl
    | pi
    | COMMENT
    ;

elementdecl
    : ELEMENT_DECL S Name S contentspec S? CLOSE
    ;

contentspec
    : 'EMPTY'
    | 'ANY'
    | PEReference
    | mixed
    | children
    ;

mixed
    : LPAREN S? PCDATA (S? PIPE S? (Name | PEReference))* S? RPAREN STAR
    | LPAREN S? PCDATA S? RPAREN
    ;

children
    : (choice | seq) (QUESTION | STAR | PLUS)?
    ;

cp
    : (Name | PEReference | choice | seq) (QUESTION | STAR | PLUS)?
    ;

choice
    : LPAREN S? cp (S? PIPE S? cp)+ S? RPAREN
    ;

seq
    : LPAREN S? cp (S? COMMA S? cp)* S? RPAREN
    ;

attlistDecl
    : ATTLIST_DECL S Name attDef* S? CLOSE
    ;

attDef
    : S Name S attType S defaultDecl
    | S PEReference
    ;

attType
    : 'CDATA'
    | 'ID'
    | 'IDREF'
    | 'IDREFS'
    | 'ENTITY'
    | 'ENTITIES'
    | 'NMTOKEN'
    | 'NMTOKENS'
    | 'NOTATION' S enumeration
    | enumeration
    | PEReference
    ;

enumeration
    : LPAREN S? Name (S? PIPE S? Name)* S? RPAREN
    ;

defaultDecl
    : REQUIRED
    | IMPLIED
    | (FIXED S)? STRING
    ;

entityDecl
    : ENTITY_DECL S (PERCENT S)? Name S entityDef S? CLOSE
    ;

entityDef
    : STRING
    | '"<a/>"'
    | '"<a>&b;</a>"'
    | '"<b a=\'c\'>x</b>"'
    | '"&#38;#60;a/>"'
    | '"&amp;"'
    | '"a"'
    | externalID (S 'NDATA' S Name)?
    ;

notationDecl
    : NOTATION_DECL S Name S externalID S? CLOSE
    ;
