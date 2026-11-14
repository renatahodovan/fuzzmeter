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

/** XML lexer derived from ANTLR v4 ref guide book example */

// $antlr-format alignTrailingComments true, columnLimit 150, maxEmptyLinesToKeep 1, reflowComments false, useTab false
// $antlr-format allowShortRulesOnASingleLine true, allowShortBlocksOnASingleLine true, minEmptyLines 0, alignSemicolons ownLine
// $antlr-format alignColons trailing, singleLineOverrulesHangingColon true, alignLexerCommands true, alignLabels true, alignTrailers true

lexer grammar XMLLexer;

fragment DefaultNameChar
    : DefaultNameStartChar
    | '-'
    | '.'
    | [0-9]
    | [\u00B7]
    | '\u0300' ..'\u036F'
    | '\u203F' ..'\u2040'
;

fragment DefaultNameStartChar
    : [_:a-zA-Z]
    | '\u2070' ..'\u218F'
    | '\u2C00' ..'\u2FEF'
    | '\u3001' ..'\uD7FF'
    | '\uF900' ..'\uFDCF'
    | '\uFDF0' ..'\uFFFD'
    | '\u{10000}' ..'\u{EFFFF}'
;

fragment DefaultHexDigit: [a-fA-F0-9];

// Default "mode": Everything OUTSIDE of a tag
BOM     : '\uFEFF';
COMMENT : '<!--' .*? '-->';
CDATA   : '<![CDATA[' .*? ']]>';
/** The document type declaration, whose internal subset libxml2 parses, entity declarations
 *  included, before the content of the document. */
DOCTYPE : '<!DOCTYPE' -> pushMode(DOCTYPE_DECL);
/** The literal alternatives are the general entities that the generated declarations declare; they
 *  are references like any other for the parser. */
EntityRef
    : '&' ('amp' | 'lt' | 'gt' | 'apos' | 'quot') ';'
    | '&' DefaultNameStartChar DefaultNameChar* ';'
    | '&a;'
    | '&b;'
    | '&c;'
    | '&d;'
    | '&e;'
    ;
CharRef : '&#' [0-9]+ ';' | '&#x' DefaultHexDigit+ ';';
SEA_WS  : [ \t\r\n]+;

OPEN         : '<'                          -> pushMode(INSIDE);
XMLDeclOpen  : '<?xml' [ \t\r\n]           -> pushMode(INSIDE);
SPECIAL_OPEN : '<?' DefaultNameStartChar DefaultNameChar* -> pushMode(PROC_INSTR);

TEXT: ~[<&]+; // match any 16 bit char other than < and &

// ----------------- Everything INSIDE of a tag ---------------------
mode INSIDE;

CLOSE         : '>'  -> popMode;
SPECIAL_CLOSE : '?>' -> popMode; // close <?xml...?>
SLASH_CLOSE   : '/>' -> popMode;
SLASH         : '/';
EQUALS        : '=';
/** The literal alternatives of STRING and Name are the vocabulary that libxml2 gives a meaning to
 *  beyond the syntax: the namespaces and the names of XML Schema, RELAX NG, XInclude and the xml
 *  prefix, the types and values of their attributes, and a few short names that the generated
 *  declarations, references and identifiers share. The parser reads them as any other string or
 *  name; a generator writes them. */
STRING
    : '"' ~[<"]* '"'
    | '\'' ~[<']* '\''
    | '"http://www.w3.org/2001/XMLSchema"'
    | '"http://www.w3.org/2001/XMLSchema-instance"'
    | '"http://relaxng.org/ns/structure/1.0"'
    | '"http://www.w3.org/2001/XInclude"'
    | '"http://www.w3.org/2003/XInclude"'
    | '"http://www.w3.org/XML/1998/namespace"'
    | '"http://www.w3.org/2001/XMLSchema-datatypes"'
    | '"urn:a"'
    | '"urn:b"'
    | '""'
    | '"xs:string"'
    | '"xs:int"'
    | '"xs:integer"'
    | '"xs:decimal"'
    | '"xs:boolean"'
    | '"xs:date"'
    | '"xs:dateTime"'
    | '"xs:time"'
    | '"xs:duration"'
    | '"xs:double"'
    | '"xs:float"'
    | '"xs:anyURI"'
    | '"xs:QName"'
    | '"xs:ID"'
    | '"xs:IDREF"'
    | '"xs:IDREFS"'
    | '"xs:NMTOKEN"'
    | '"xs:token"'
    | '"xs:language"'
    | '"xs:hexBinary"'
    | '"xs:base64Binary"'
    | '"xs:positiveInteger"'
    | '"xs:nonNegativeInteger"'
    | '"xs:anyType"'
    | '"xs:anySimpleType"'
    | '"string"'
    | '"token"'
    | '"int"'
    | '"integer"'
    | '"decimal"'
    | '"boolean"'
    | '"double"'
    | '"date"'
    | '"unbounded"'
    | '"0"'
    | '"1"'
    | '"2"'
    | '"-1"'
    | '"10"'
    | '"true"'
    | '"false"'
    | '"qualified"'
    | '"unqualified"'
    | '"required"'
    | '"optional"'
    | '"prohibited"'
    | '"lax"'
    | '"skip"'
    | '"strict"'
    | '"##any"'
    | '"##other"'
    | '"##local"'
    | '"##targetNamespace"'
    | '"#all"'
    | '"extension"'
    | '"restriction"'
    | '"substitution"'
    | '"preserve"'
    | '"default"'
    | '"en"'
    | '"xml"'
    | '"text"'
    | '"choice"'
    | '"interleave"'
    | '"a"'
    | '"b"'
    | '"c"'
    | '"root"'
    | '"a b"'
    | '"."'
    | '"@a"'
    | '"a/b"'
    | '".//a"'
    | '"[a-z]+"'
    | '"\\d+"'
    | '"&a;"'
    | '"&#60;"'
    | '"&lt;"'
    | '"xpointer(/)"'
    | '"xpointer(//a)"'
    | '"element(/1)"'
    | '"element(/1/1)"'
    ;
Name
    : NameStartChar NameChar*
    | 'a'
    | 'b'
    | 'c'
    | 'd'
    | 'e'
    | 'root'
    | 'doc'
    | 'item'
    | 'xml:lang'
    | 'xml:space'
    | 'xml:base'
    | 'xml:id'
    | 'xmlns'
    | 'xmlns:xs'
    | 'xmlns:xsd'
    | 'xmlns:xsi'
    | 'xmlns:xi'
    | 'xmlns:a'
    | 'xmlns:b'
    | 'a:a'
    | 'a:b'
    | 'b:a'
    | 'xsi:type'
    | 'xsi:nil'
    | 'xsi:schemaLocation'
    | 'xsi:noNamespaceSchemaLocation'
    | 'xi:include'
    | 'xi:fallback'
    | 'href'
    | 'parse'
    | 'xpointer'
    | 'encoding'
    | 'accept'
    | 'accept-language'
    | 'xs:schema'
    | 'xs:element'
    | 'xs:attribute'
    | 'xs:complexType'
    | 'xs:simpleType'
    | 'xs:sequence'
    | 'xs:choice'
    | 'xs:all'
    | 'xs:group'
    | 'xs:attributeGroup'
    | 'xs:any'
    | 'xs:anyAttribute'
    | 'xs:restriction'
    | 'xs:extension'
    | 'xs:simpleContent'
    | 'xs:complexContent'
    | 'xs:enumeration'
    | 'xs:pattern'
    | 'xs:length'
    | 'xs:minLength'
    | 'xs:maxLength'
    | 'xs:minInclusive'
    | 'xs:maxInclusive'
    | 'xs:minExclusive'
    | 'xs:maxExclusive'
    | 'xs:totalDigits'
    | 'xs:fractionDigits'
    | 'xs:whiteSpace'
    | 'xs:list'
    | 'xs:union'
    | 'xs:key'
    | 'xs:keyref'
    | 'xs:unique'
    | 'xs:selector'
    | 'xs:field'
    | 'xs:import'
    | 'xs:include'
    | 'xs:redefine'
    | 'xs:annotation'
    | 'xs:documentation'
    | 'xs:appinfo'
    | 'xs:notation'
    | 'name'
    | 'type'
    | 'ref'
    | 'minOccurs'
    | 'maxOccurs'
    | 'base'
    | 'value'
    | 'use'
    | 'default'
    | 'fixed'
    | 'targetNamespace'
    | 'elementFormDefault'
    | 'attributeFormDefault'
    | 'mixed'
    | 'abstract'
    | 'nillable'
    | 'substitutionGroup'
    | 'processContents'
    | 'namespace'
    | 'xpath'
    | 'refer'
    | 'itemType'
    | 'memberTypes'
    | 'schemaLocation'
    | 'final'
    | 'block'
    | 'form'
    | 'id'
    | 'version'
    | 'blockDefault'
    | 'finalDefault'
    | 'public'
    | 'system'
    | 'grammar'
    | 'start'
    | 'define'
    | 'parentRef'
    | 'externalRef'
    | 'include'
    | 'element'
    | 'attribute'
    | 'group'
    | 'interleave'
    | 'choice'
    | 'optional'
    | 'zeroOrMore'
    | 'oneOrMore'
    | 'list'
    | 'empty'
    | 'text'
    | 'notAllowed'
    | 'data'
    | 'param'
    | 'except'
    | 'anyName'
    | 'nsName'
    | 'div'
    | 'ns'
    | 'datatypeLibrary'
    | 'combine'
    ;
/** A name with bytes that are not UTF-8, in a document of another encoding, which the parser reads
 *  as UTF-8 with them escaped (a byte B is U+DC00 + B). It is a Name for the parser, and no
 *  generated name has such a character. */
RawName       : (NameStartChar | RawByte) (NameChar | RawByte)* -> type(Name);
S             : [ \t\r\n]+;

fragment DIGIT: [0-9];

fragment RawByte: '\uDC80' ..'\uDCFF';

fragment NameChar:
    NameStartChar
    | '-'
    | '.'
    | DIGIT
    | [\u00B7]
    | '\u0300' ..'\u036F'
    | '\u203F' ..'\u2040'
;

fragment NameStartChar:
    [_:a-zA-Z]
    | '\u2070' ..'\u218F'
    | '\u2C00' ..'\u2FEF'
    | '\u3001' ..'\uD7FF'
    | '\uF900' ..'\uFDCF'
    | '\uFDF0' ..'\uFFFD'
    | '\u{10000}' ..'\u{EFFFF}'
;

// ----------------- The document type declaration ---------------------
mode DOCTYPE_DECL;

DOCTYPE_CLOSE  : '>' -> type(CLOSE), popMode;
SUBSET_OPEN    : '[' -> pushMode(INT_SUBSET);
DOCTYPE_S      : [ \t\r\n]+ -> type(S);
DOCTYPE_STRING : ('"' ~["]* '"' | '\'' ~[']* '\'') -> type(STRING);
DOCTYPE_NAME   : (NameStartChar | RawByte) (NameChar | RawByte)* -> type(Name);

// ----------------- Its internal subset ---------------------
mode INT_SUBSET;

SUBSET_CLOSE   : ']' -> popMode;
SUBSET_S       : [ \t\r\n]+ -> type(S);
SUBSET_COMMENT : '<!--' .*? '-->' -> type(COMMENT);
SUBSET_PI      : '<?' DefaultNameStartChar DefaultNameChar* -> type(SPECIAL_OPEN), pushMode(PROC_INSTR);
ELEMENT_DECL   : '<!ELEMENT' -> pushMode(MARKUP_DECL);
ATTLIST_DECL   : '<!ATTLIST' -> pushMode(MARKUP_DECL);
ENTITY_DECL    : '<!ENTITY' -> pushMode(MARKUP_DECL);
NOTATION_DECL  : '<!NOTATION' -> pushMode(MARKUP_DECL);
/** The literal alternatives are the parameter entities that the generated declarations declare. */
PEReference
    : '%' DefaultNameStartChar DefaultNameChar* ';'
    | '%a;'
    | '%b;'
    | '%c;'
    ;

// ----------------- A markup declaration of the internal subset ---------------------
mode MARKUP_DECL;

DECL_CLOSE     : '>' -> type(CLOSE), popMode;
DECL_S         : [ \t\r\n]+ -> type(S);
DECL_STRING    : ('"' ~["]* '"' | '\'' ~[']* '\'') -> type(STRING);
DECL_PEREF     : '%' (NameStartChar | RawByte) (NameChar | RawByte)* ';' -> type(PEReference);
PERCENT        : '%';
LPAREN         : '(';
RPAREN         : ')';
PIPE           : '|';
COMMA          : ',';
QUESTION       : '?';
STAR           : '*';
PLUS           : '+';
PCDATA         : '#PCDATA';
REQUIRED       : '#REQUIRED';
IMPLIED        : '#IMPLIED';
FIXED          : '#FIXED';
/** Names, name tokens and the keywords of the declarations (EMPTY, CDATA, SYSTEM, ...). */
DECL_NAME      : (NameChar | RawByte)+ -> type(Name);

// ----------------- Handle <? ... ?> ---------------------
mode PROC_INSTR;

PI : ( [ \t\r\n] .*? )? '?>' -> popMode; // the data of the instruction, and its close ?>
