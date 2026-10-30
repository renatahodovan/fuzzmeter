/*

MIT license

Author: Ken Domino, October 2023

Based on previous work of: Kazunori Sakamoto, Alexander Alexeev

*/

/*
 * The Lua parser grammar of ../LuaParser.g4 (with the lexer grammar ../LuaLexer.g4), reshaped
 * for Gramatron, which turns the grammar into a finite automaton whose walks are strings. The
 * automaton keeps no trees, so what only shapes the tree is left out; the language stays the same.
 *
 * - exp is flat: the precedence and associativity of the operators (the order of the
 *   alternatives, <assoc = right>) only decide the shape of the tree.
 * - prefixexp, functioncall and var are a primary expression followed by suffixes, as in
 *   lparser.c, instead of the nested repetitions that ANTLR needs for parsing; this halves the
 *   ways an expression can start, which every automaton state that can start one repeats.
 *   The semantic predicate of prefixexp only steers the parser (no converted grammar has it).
 *
 * gramatron.json is this grammar converted by fuzzers/bnf/convert.py into the input format of
 * Gramatron's preprocessor.
 */

parser grammar LuaParser;

options {
    tokenVocab = LuaLexer;
}

start_
    : chunk EOF
    ;

chunk
    : block
    ;

block
    : stat* retstat?
    ;

stat
    : ';'
    | varlist '=' explist
    | functioncall
    | label
    | 'break'
    | 'goto' NAME
    | 'do' block 'end'
    | 'while' exp 'do' block 'end'
    | 'repeat' block 'until' exp
    | 'if' exp 'then' block ('elseif' exp 'then' block)* ('else' block)? 'end'
    | 'for' NAME '=' exp ',' exp (',' exp)? 'do' block 'end'
    | 'for' namelist 'in' explist 'do' block 'end'
    | 'function' funcname funcbody
    | 'local' 'function' NAME funcbody
    | 'global' 'function' NAME funcbody
    | 'local' localattnamelist ('=' explist)?
    | 'global' globalattnamelist ('=' explist)?
    | 'global' globalattrib? '*'
    ;

localattnamelist
    : localattrib? NAME localattrib? (',' NAME localattrib?)*
    ;

globalattnamelist
    : globalattrib? NAME globalattrib? (',' NAME globalattrib?)*
    ;

localattrib
    : '<' NAME '>'
    ;

globalattrib
    : '<' NAME '>'
    ;

retstat
    : 'return' explist? ';'?
    ;

label
    : '::' NAME '::'
    ;

funcname
    : NAME ('.' NAME)* (':' NAME)?
    ;

varlist
    : var (',' var)*
    ;

namelist
    : NAME (',' NAME)*
    ;

explist
    : exp (',' exp)*
    ;

exp
    : unop* operand (binop unop* operand)*
    ;

unop
    : 'not'
    | '#'
    | '-'
    | '~'
    ;

binop
    : '^'
    | '*' | '/' | '%' | '//'
    | '+' | '-'
    | '..'
    | '<<' | '>>'
    | '&'
    | '~'
    | '|'
    | '<' | '>' | '<=' | '>=' | '~=' | '=='
    | 'and'
    | 'or'
    ;

operand
    : 'nil'
    | 'false'
    | 'true'
    | number
    | string
    | '...'
    | functiondef
    | prefixexp
    | tableconstructor
    ;

primaryexp
    : NAME
    | '(' exp ')'
    ;

prefixexp
    : primaryexp suffix*
    ;

suffix
    : index
    | call
    ;

index
    : '[' exp ']'
    | '.' NAME
    ;

call
    : args
    | ':' NAME args
    ;

var
    : NAME
    | primaryexp suffix* index
    ;

functioncall
    : primaryexp suffix* call
    ;

args
    : '(' explist? ')'
    | tableconstructor
    | string
    ;

functiondef
    : 'function' funcbody
    ;

funcbody
    : '(' parlist ')' block 'end'
    ;

parlist
    : namelist (',' varargparam)?
    | varargparam
    |
    ;

varargparam
    : '...' NAME?
    ;

tableconstructor
    : '{' fieldlist? '}'
    ;

fieldlist
    : field (fieldsep field)* fieldsep?
    ;

field
    : '[' exp ']' '=' exp
    | NAME '=' exp
    | exp
    ;

fieldsep
    : ','
    | ';'
    ;

number
    : INT
    | HEX
    | FLOAT
    | HEX_FLOAT
    ;

string
    : NORMALSTRING
    | CHARSTRING
    | LONGSTRING
    ;
