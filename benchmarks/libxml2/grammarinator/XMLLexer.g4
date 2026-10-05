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
/** Keep a document type declaration as one token. libxml2 parses its
 *  internal subset, including entity declarations, before document content.
 */
DOCTYPE
    : '<!DOCTYPE' ( ~[>'"[] | '"' ~["]* '"' | '\'' ~[']* '\'' )*
      ('[' ( '<!--' .*? '-->' | '<?' .*? '?>' | '"' ~["]* '"'
            | '\'' ~[']* '\'' | ~["'\]] )* ']' [ \t\r\n]*)? '>'
    ;
EntityRef
    : '&' ('amp' | 'lt' | 'gt' | 'apos' | 'quot') ';'
    | '&' DefaultNameStartChar DefaultNameChar* ';'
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
STRING        : '"' ~[<"]* '"' | '\'' ~[<']* '\'';
Name          : NameStartChar NameChar*;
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

// ----------------- Handle <? ... ?> ---------------------
mode PROC_INSTR;

PI : ( [ \t\r\n] .*? )? '?>' -> popMode; // the data of the instruction, and its close ?>
