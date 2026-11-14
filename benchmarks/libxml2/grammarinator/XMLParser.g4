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
    : Name S? EQUALS S? STRING
    ;

encodingDecl
    : S Name S? EQUALS S? STRING
    ;

sdDecl
    : S Name S? EQUALS S? STRING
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

pi
    : SPECIAL_OPEN PI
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

/** The internal subset, read declaration by declaration, so that a parsed declaration is a tree
 *  that a generator can rebuild and mutate. The keywords (EMPTY, CDATA, SYSTEM, NDATA, ...) are
 *  names for the parser. */
doctypedecl
    : DOCTYPE S Name (S externalID)? S? (SUBSET_OPEN intSubset SUBSET_CLOSE S?)? CLOSE
    ;

externalID
    : Name S STRING (S STRING)?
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
    : Name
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
    : Name
    | Name S enumeration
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
    | externalID (S Name S Name)?
    ;

notationDecl
    : NOTATION_DECL S Name S externalID S? CLOSE
    ;
