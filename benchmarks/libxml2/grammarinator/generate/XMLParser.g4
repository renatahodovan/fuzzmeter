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

// The generation grammar of XML, for Grammarinator and, converted, for the BNF-based fuzzers. It
// has the rules of XMLParser.g4 with what generating needs besides:
//
// - The XML declaration and the markup declarations of the internal subset have their keywords
//   and fixed values ('version', '"1.0"', the encodings that decode any byte, 'EMPTY', 'CDATA',
//   'SYSTEM', ...), which are names and strings for the parser.
// - A context-free grammar cannot match an end tag to its start tag, and libxml2 parses XML
//   Schema and RELAX NG strictly, so the elements whose names libxml2 gives a meaning to (and a
//   few short ones that the declarations use) also come with their end tag (knownElement), and
//   the namespace declarations that give them that meaning are attributes of their own
//   (nsDeclaration).
// - The values of the entity declarations may hold markup, which a string inside a tag may not.
//
// The added rules and alternatives only generate: everything of a parsed document is still
// derivable along the rules of XMLParser.g4, so the BNF-based fuzzers can start from the seeds.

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
    : '<a' attributes ('/>' | CLOSE content '</a>')
    | '<b' attributes ('/>' | CLOSE content '</b>')
    | '<root' attributes ('/>' | CLOSE content '</root>')
    | '<xs:schema' attributes ('/>' | CLOSE content '</xs:schema>')
    | '<xs:element' attributes ('/>' | CLOSE content '</xs:element>')
    | '<xs:attribute' attributes ('/>' | CLOSE content '</xs:attribute>')
    | '<xs:complexType' attributes ('/>' | CLOSE content '</xs:complexType>')
    | '<xs:simpleType' attributes ('/>' | CLOSE content '</xs:simpleType>')
    | '<xs:sequence' attributes ('/>' | CLOSE content '</xs:sequence>')
    | '<xs:choice' attributes ('/>' | CLOSE content '</xs:choice>')
    | '<xs:all' attributes ('/>' | CLOSE content '</xs:all>')
    | '<xs:group' attributes ('/>' | CLOSE content '</xs:group>')
    | '<xs:attributeGroup' attributes ('/>' | CLOSE content '</xs:attributeGroup>')
    | '<xs:any' attributes ('/>' | CLOSE content '</xs:any>')
    | '<xs:anyAttribute' attributes ('/>' | CLOSE content '</xs:anyAttribute>')
    | '<xs:restriction' attributes ('/>' | CLOSE content '</xs:restriction>')
    | '<xs:extension' attributes ('/>' | CLOSE content '</xs:extension>')
    | '<xs:simpleContent' attributes ('/>' | CLOSE content '</xs:simpleContent>')
    | '<xs:complexContent' attributes ('/>' | CLOSE content '</xs:complexContent>')
    | '<xs:enumeration' attributes ('/>' | CLOSE content '</xs:enumeration>')
    | '<xs:pattern' attributes ('/>' | CLOSE content '</xs:pattern>')
    | '<xs:minLength' attributes ('/>' | CLOSE content '</xs:minLength>')
    | '<xs:maxLength' attributes ('/>' | CLOSE content '</xs:maxLength>')
    | '<xs:minInclusive' attributes ('/>' | CLOSE content '</xs:minInclusive>')
    | '<xs:maxInclusive' attributes ('/>' | CLOSE content '</xs:maxInclusive>')
    | '<xs:list' attributes ('/>' | CLOSE content '</xs:list>')
    | '<xs:union' attributes ('/>' | CLOSE content '</xs:union>')
    | '<xs:key' attributes ('/>' | CLOSE content '</xs:key>')
    | '<xs:keyref' attributes ('/>' | CLOSE content '</xs:keyref>')
    | '<xs:unique' attributes ('/>' | CLOSE content '</xs:unique>')
    | '<xs:selector' attributes ('/>' | CLOSE content '</xs:selector>')
    | '<xs:field' attributes ('/>' | CLOSE content '</xs:field>')
    | '<xs:annotation' attributes ('/>' | CLOSE content '</xs:annotation>')
    | '<xs:documentation' attributes ('/>' | CLOSE content '</xs:documentation>')
    | '<grammar' attributes ('/>' | CLOSE content '</grammar>')
    | '<start' attributes ('/>' | CLOSE content '</start>')
    | '<define' attributes ('/>' | CLOSE content '</define>')
    | '<ref' attributes ('/>' | CLOSE content '</ref>')
    | '<element' attributes ('/>' | CLOSE content '</element>')
    | '<attribute' attributes ('/>' | CLOSE content '</attribute>')
    | '<group' attributes ('/>' | CLOSE content '</group>')
    | '<interleave' attributes ('/>' | CLOSE content '</interleave>')
    | '<choice' attributes ('/>' | CLOSE content '</choice>')
    | '<optional' attributes ('/>' | CLOSE content '</optional>')
    | '<zeroOrMore' attributes ('/>' | CLOSE content '</zeroOrMore>')
    | '<oneOrMore' attributes ('/>' | CLOSE content '</oneOrMore>')
    | '<list' attributes ('/>' | CLOSE content '</list>')
    | '<mixed' attributes ('/>' | CLOSE content '</mixed>')
    | '<empty' attributes ('/>' | CLOSE content '</empty>')
    | '<text' attributes ('/>' | CLOSE content '</text>')
    | '<data' attributes ('/>' | CLOSE content '</data>')
    | '<value' attributes ('/>' | CLOSE content '</value>')
    | '<param' attributes ('/>' | CLOSE content '</param>')
    | '<except' attributes ('/>' | CLOSE content '</except>')
    | '<anyName' attributes ('/>' | CLOSE content '</anyName>')
    | '<nsName' attributes ('/>' | CLOSE content '</nsName>')
    | '<xi:include' attributes ('/>' | CLOSE content '</xi:include>')
    | '<xi:fallback' attributes ('/>' | CLOSE content '</xi:fallback>')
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
