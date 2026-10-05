/*
 * Copyright (c) 2014-2023 by Bart Kiers
 *
 * The MIT license.
 *
 * Permission is hereby granted, free of charge, to any person
 * obtaining a copy of this software and associated documentation
 * files (the "Software"), to deal in the Software without
 * restriction, including without limitation the rights to use,
 * copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following
 * conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
 * OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
 * HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
 * WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
 * OTHER DEALINGS IN THE SOFTWARE.
 *
 * Project      : PCRE2 Parser, an ANTLR 4 grammar for PCRE2's default syntax
 * Developed by : Bart Kiers, bart@big-o.nl
 * Also see     : https://github.com/bkiers/pcre-parser
 *
 * Tracks syntax accepted by the default pcre2_compile() configuration.
 */

// $antlr-format alignTrailingComments true, columnLimit 150, minEmptyLines 1, maxEmptyLinesToKeep 1, reflowComments false, useTab false
// $antlr-format allowShortRulesOnASingleLine false, allowShortBlocksOnASingleLine true, alignSemicolons hanging, alignColons hanging

/*
 * The grammar ../PCRE.g4 for Gramatron, unchanged: once the converter
 * has fused the runs of tokens, every terminal of it is on a transition of Gramatron's automaton
 * at the stack limit 6, so there is nothing to win by reshaping it.
 *
 * gramatron.json is this grammar converted by fuzzers/bnf/convert.py into the input format of
 * Gramatron's preprocessor.
 */

grammar PCRE;

pcre
    : alternation EOF
    ;

alternation
    : expr ('|' expr)*
    ;

expr
    : element*
    ;

element
    : atom quantifier?
    ;

atom
    : extended_character_class
    | option_setting
    | backtracking_control
    | callout
    | capture
    | atomic_group
    | lookaround
    | named_lookaround
    | script_run_group
    | scan_substring
    | backreference
    | subroutine_reference
    | conditional_pattern
    | comment
    | character
    | character_type
    | character_class
    | posix_character_class
    | builtin_identifier
    | letter
    | digit
    | anchor
    | match_point_reset
    | quoting
    | other
    ;

capture
    : '(' (
        alternation
        | '?' (
            '<' name '>' alternation
            | '\'' name '\'' alternation
            | 'P' '<' name '>' alternation
            | '^'? option_setting_flag* ( '-' option_setting_flag*)? ':' alternation
            | '|' alternation
        )
    ) ')'
    ;

atomic_group
    : '(' '?' '>' alternation ')'
    ;

lookaround
    : '(' '?' ('=' | '!' | '<' '=' | '<' '!' | '*' | '<' '*') alternation ')'
    ;

named_lookaround
    : '(' '*' (
        PositiveLookahead
        | Pla
        | NegativeLookahead
        | Nla
        | PositiveLookbehind
        | Plb
        | NegativeLookbehind
        | Nlb
        | NonAtomicPositiveLookahead
        | Napla
        | NonAtomicPositiveLookbehind
        | Naplb
        | Atomic
    ) ':' alternation ')'
    ;

script_run_group
    : '(' '*' (ScriptRun | Sr | AtomicScriptRun | Asr) ':' alternation ')'
    ;

scan_substring
    : '(' '*' (Scs | ScanSubstring) ':' '(' reference_argument (',' reference_argument)* ')' alternation ')'
    ;

reference_argument
    : ( '+' | '-')? digits
    | '<' name '>'
    | '\'' name '\''
    ;

backreference
    : '\\' (
        'g' ( '+' | '-')? digits
        | 'g' '{' Blank* ( '+' | '-')? digits Blank* '}'
        | 'g' '{' Blank* name Blank* '}'
        | 'k' '<' name '>'
        | 'k' '\'' name '\''
        | 'k' '{' Blank* name Blank* '}'
    )
    | '(' '?' 'P' '=' name ')'
    ;

subroutine_reference
    : '(' '?' ('R' | ( '+' | '-')? digits | '&' name | 'P' '>' name) ( '(' reference_argument (',' reference_argument)* ')')? ')'
    | '\\' 'g' (
        '<' name '>'
        | '\'' name '\''
        | '<' ( '+' | '-')? digits '>'
        | '\'' ( '+' | '-')? digits '\''
    )
    ;

conditional_pattern
    : '(' '?' (
        '(' (
            ( '+' | '-')? digits
            | '<' name '>'
            | '\'' name '\''
            | 'R' digits?
            | 'R' '&' name
            | Version '>'? '=' digits ( '.' digits)?
            | name
        ) ')'
        | callout
        | lookaround
        | named_lookaround
    ) expr ('|' no_pattern = expr)? ')'
    ;

comment
    : '(' '?' '#' ~')'* ')'
    ;

quantifier
    : ('?' | '*' | '+') (possessive = '+' | lazy = '?')?
    | '{' Blank* (from = digits Blank* ( ',' Blank* to = digits? Blank*)? | ',' Blank* to = digits Blank*) '}' ( possessive = '+' | lazy = '?')?
    ;

option_setting
    : '(' (
        '*' (
            utf '8'?
            | ucp
            | no_auto_possess
            | no_start_opt
            | no_jit
            | no_dotstar_anchor
            | newline_conventions
            | limit_match '=' digits
            | limit_depth '=' digits
            | limit_heap '=' digits
            | limit_recursion '=' digits
            | bsr_anycrlf
            | bsr_unicode
            | Notempty
            | NotemptyAtstart
        )
        | '?' '^'? option_setting_flag* ( '-' option_setting_flag*)?
    ) ')'
    ;

option_setting_flag
    : 'i'
    | 'J'
    | 'm'
    | 'n'
    | 's'
    | 'U'
    | 'x'
    ;

backtracking_control
    : '(' '*' (
        accept_ ( ':' verb_name?)?
        | fail ( ':' verb_name?)?
        | mark? ':' verb_name
        | commit ( ':' verb_name?)?
        | prune ( ':' verb_name?)?
        | skip ( ':' verb_name?)?
        | then ( ':' verb_name?)?
    ) ')'
    ;

verb_name
    : ~')'+
    ;

callout
    : '(' '?' 'C' digits? ')'
    | '(' '?' 'C' ('\'' any_token*? '\'' | '"' any_token*? '"' | '`' any_token*? '`' | '^' any_token*? '^' | '%' any_token*? '%' | '#' any_token*? '#' | '$' any_token*? '$' | '{' any_token*? '}') ')'
    ;

newline_conventions
    : cr
    | lf
    | crlf
    | anycrlf
    | any
    | nul
    ;

character
    : '\\' (
        'a'
        | 'c' any_token
        | 'e'
        | 'f'
        | 'n'
        | 'r'
        | 't'
        | digit (digit digit?)? // can also be a backreference
        | 'o' '{' octal_digit+ '}'
        | 'x' hex hex?
        | 'x' '{' hex+ '}'
        | 'N' '{' 'U' '+' hex+ '}'
    )
    ;

character_type
    : '.'
    | '\\' (
        'C'
        | 'd'
        | 'D'
        | 'h'
        | 'H'
        | 'N'
        | 'p' '{' '^'? name ( '=' name)? '&'? '}'
        | 'P' '{' name ( '=' name)? '&'? '}'
        | 'p' letter letter?
        | 'R'
        | 's'
        | 'S'
        | 'v'
        | 'V'
        | 'w'
        | 'W'
        | 'X'
    )
    ;

extended_character_class
    : '(' '?' '[' extended_character_class_item* ']' ')'
    ;

extended_character_class_item
    : character_class
    | posix_character_class
    | character
    | character_type
    | quoting
    | '(' extended_character_class_item* ')'
    | '+'
    | '|'
    | '-'
    | '&'
    | '^'
    | '!'
    | Blank
    ;

character_class
    : '[' negate = '^'? ']' character_class_atom* ']'
    | '[' negate = '^'? character_class_atom+ ']'
    ;

character_class_atom
    : character_class_range
    | posix_character_class
    | character
    | character_type
    | quoting
    | '\\' ( 'b' | 'g' | 'k')
    | ~( '\\' | ']')
    ;

character_class_range
    : character_class_range_atom '-' character_class_range_atom
    ;

character_class_range_atom
    : character
    | quoting
    | ~(']' | '\\')
    ;

posix_character_class
    : '[' ':' negate = '^'? letters ':' ']'
    ;

anchor
    : '\\' ('b' | 'B' | 'A' | 'z' | 'Z' | 'G')
    | '^'
    | '$'
    ;

match_point_reset
    : '\\' 'K'
    ;

quoting
    : '\\' (
        'Q' any_token*? ( '\\' 'E' | EOF)
        | 'E'
        | OTHER
        | Blank
        | '!'
        | '"'
        | '#'
        | '$'
        | '%'
        | '&'
        | '\''
        | '('
        | ')'
        | '*'
        | '+'
        | ','
        | '-'
        | '.'
        | '/'
        | ':'
        | ';'
        | '<'
        | '='
        | '>'
        | '?'
        | '@'
        | '['
        | '\\'
        | ']'
        | '^'
        | '_'
        | '`'
        | '{'
        | '|'
        | '}'
        | '~'
    )
    ;

// Helper rules

// Any token. It spells out the wildcard '.', which has no derivation in the converted grammars.
any_token
    : ~'\\'
    | '\\'
    ;

digits
    : digit+
    ;

digit
    : D0
    | D1
    | D2
    | D3
    | D4
    | D5
    | D6
    | D7
    | D8
    | D9
    ;

octal_digit
    : D0
    | D1
    | D2
    | D3
    | D4
    | D5
    | D6
    | D7
    ;

hex
    : digit
    | 'a'
    | 'b'
    | 'c'
    | 'd'
    | 'e'
    | 'f'
    | 'A'
    | 'B'
    | 'C'
    | 'D'
    | 'E'
    | 'F'
    ;

letters
    : (letter | builtin_identifier)+
    ;

letter
    : 'a'
    | 'b'
    | 'c'
    | 'd'
    | 'e'
    | 'f'
    | 'g'
    | 'h'
    | 'i'
    | 'j'
    | 'k'
    | 'l'
    | 'm'
    | 'n'
    | 'o'
    | 'p'
    | 'q'
    | 'r'
    | 's'
    | 't'
    | 'u'
    | 'v'
    | 'w'
    | 'x'
    | 'y'
    | 'z'
    | 'A'
    | 'B'
    | 'C'
    | 'D'
    | 'E'
    | 'F'
    | 'G'
    | 'H'
    | 'I'
    | 'J'
    | 'K'
    | 'L'
    | 'M'
    | 'N'
    | 'O'
    | 'P'
    | 'Q'
    | 'R'
    | 'S'
    | 'T'
    | 'U'
    | 'V'
    | 'W'
    | 'X'
    | 'Y'
    | 'Z'
    | '_'
    ;

name
    : builtin_identifier
    | (letter | '_' | builtin_identifier) (letter | '_' | digit | builtin_identifier)*
    ;

builtin_identifier
    : BuiltinName
    | Utf
    | Ucp
    | NoAutoPossess
    | NoStartOpt
    | NoJit
    | NoDotstarAnchor
    | Cr
    | Lf
    | Crlf
    | Anycrlf
    | Any
    | Nul
    | LimitMatch
    | LimitDepth
    | LimitHeap
    | LimitRecursion
    | BsrAnycrlf
    | BsrUnicode
    | Accept
    | Fail
    | 'F'
    | Mark
    | Commit
    | Prune
    | Skip
    | Then
    | Error
    | Nothing
    | Notempty
    | NotemptyAtstart
    | Version
    | PositiveLookahead
    | Pla
    | NegativeLookahead
    | Nla
    | PositiveLookbehind
    | Plb
    | NegativeLookbehind
    | Nlb
    | NonAtomicPositiveLookahead
    | Napla
    | NonAtomicPositiveLookbehind
    | Naplb
    | ScriptRun
    | Sr
    | AtomicScriptRun
    | Asr
    | Atomic
    | ScanSubstring
    | Scs
    ;

other
    : '{'
    | '}'
    | ']'
    | ','
    | '-'
    | '_'
    | '='
    | '&'
    | '<'
    | '>'
    | '\''
    | ':'
    | '#'
    | '!'
    | '"'
    | '%'
    | '/'
    | ';'
    | '@'
    | '`'
    | '~'
    | Blank
    | OTHER
    ;

utf
    : Utf
    ;

ucp
    : Ucp
    ;

no_auto_possess
    : NoAutoPossess
    ;

no_start_opt
    : NoStartOpt
    ;

no_jit
    : NoJit
    ;

no_dotstar_anchor
    : NoDotstarAnchor
    ;

cr
    : Cr
    ;

lf
    : Lf
    ;

crlf
    : Crlf
    ;

anycrlf
    : Anycrlf
    ;

any
    : Any
    ;

nul
    : Nul
    ;

limit_match
    : LimitMatch
    ;

limit_depth
    : LimitDepth
    ;

limit_heap
    : LimitHeap
    ;

limit_recursion
    : LimitRecursion
    ;

bsr_anycrlf
    : BsrAnycrlf
    ;

bsr_unicode
    : BsrUnicode
    ;

accept_
    : Accept
    ;

fail
    : Fail
    | 'F'
    | Error
    | Nothing
    ;

mark
    : Mark
    ;

commit
    : Commit
    ;

prune
    : Prune
    ;

skip
    : Skip
    ;

then
    : Then
    ;

/// \      general escape character with several uses
BSlash
    : '\\'
    ;

/// $      assert end of string (or line, in multiline mode)
Dollar
    : '$'
    ;

/// .      match any character except newline (by default)
Dot
    : '.'
    ;

/// [      start character class definition
OBrack
    : '['
    ;

/// ^      assert start of string (or line, in multiline mode)
Caret
    : '^'
    ;

/// |      start of alternative branch
Pipe
    : '|'
    ;

/// ?      extends the meaning of (, also 0 or 1 quantifier.txt, also quantifier.txt minimizer
QMark
    : '?'
    ;

/// *      0 or more quantifier.txt
Star
    : '*'
    ;

/// +      1 or more quantifier.txt, also "possessive quantifier.txt"
Plus
    : '+'
    ;

/// {      start min/max quantifier.txt
OBrace
    : '{'
    ;

CBrace
    : '}'
    ;

/// (      start subpattern
OPar
    : '('
    ;

/// )      end subpattern
CPar
    : ')'
    ;

/// ]      terminates the character class
CBrack
    : ']'
    ;

Comma
    : ','
    ;

Dash
    : '-'
    ;

UScore
    : '_'
    ;

Eq
    : '='
    ;

Amp
    : '&'
    ;

Lt
    : '<'
    ;

Gt
    : '>'
    ;

Quote
    : '\''
    ;

Col
    : ':'
    ;

Hash
    : '#'
    ;

Excl
    : '!'
    ;

DQuote
    : '"'
    ;

Percent
    : '%'
    ;

Slash
    : '/'
    ;

Semi
    : ';'
    ;

At
    : '@'
    ;

BQuote
    : '`'
    ;

Tilde
    : '~'
    ;

Au
    : 'A'
    ;

Bu
    : 'B'
    ;

Cu
    : 'C'
    ;

Du
    : 'D'
    ;

Eu
    : 'E'
    ;

Fu
    : 'F'
    ;

Gu
    : 'G'
    ;

Hu
    : 'H'
    ;

Iu
    : 'I'
    ;

Ju
    : 'J'
    ;

Ku
    : 'K'
    ;

Lu
    : 'L'
    ;

Mu
    : 'M'
    ;

Nu
    : 'N'
    ;

Ou
    : 'O'
    ;

Pu
    : 'P'
    ;

Qu
    : 'Q'
    ;

Ru
    : 'R'
    ;

Su
    : 'S'
    ;

Tu
    : 'T'
    ;

Uu
    : 'U'
    ;

Vu
    : 'V'
    ;

Wu
    : 'W'
    ;

Xu
    : 'X'
    ;

Yu
    : 'Y'
    ;

Zu
    : 'Z'
    ;

Al
    : 'a'
    ;

Bl
    : 'b'
    ;

Cl
    : 'c'
    ;

Dl
    : 'd'
    ;

El
    : 'e'
    ;

Fl
    : 'f'
    ;

Gl
    : 'g'
    ;

Hl
    : 'h'
    ;

Il
    : 'i'
    ;

Jl
    : 'j'
    ;

Kl
    : 'k'
    ;

Ll
    : 'l'
    ;

// Exact, engine-recognized words are single lexer tokens so parser rules can
// consume them atomically and Grammarinator can choose useful builtin values.
Utf: 'UTF';
Ucp: 'UCP';
NoAutoPossess: 'NO_AUTO_POSSESS';
NoStartOpt: 'NO_START_OPT';
NoJit: 'NO_JIT';
NoDotstarAnchor: 'NO_DOTSTAR_ANCHOR';
Cr: 'CR';
Lf: 'LF';
Crlf: 'CRLF';
Anycrlf: 'ANYCRLF';
Any: 'ANY';
Nul: 'NUL';
LimitMatch: 'LIMIT_MATCH';
LimitDepth: 'LIMIT_DEPTH';
LimitHeap: 'LIMIT_HEAP';
LimitRecursion: 'LIMIT_RECURSION';
BsrAnycrlf: 'BSR_ANYCRLF';
BsrUnicode: 'BSR_UNICODE';
Accept: 'ACCEPT';
Fail: 'FAIL';
Mark: 'MARK';
Commit: 'COMMIT';
Prune: 'PRUNE';
Skip: 'SKIP';
Then: 'THEN';
Error: 'ERROR';
Nothing: 'NOTHING';
Notempty: 'NOTEMPTY';
NotemptyAtstart: 'NOTEMPTY_ATSTART';
Version: 'VERSION';
PositiveLookahead: 'positive_lookahead';
Pla: 'pla';
NegativeLookahead: 'negative_lookahead';
Nla: 'nla';
PositiveLookbehind: 'positive_lookbehind';
Plb: 'plb';
NegativeLookbehind: 'negative_lookbehind';
Nlb: 'nlb';
NonAtomicPositiveLookahead: 'non_atomic_positive_lookahead';
Napla: 'napla';
NonAtomicPositiveLookbehind: 'non_atomic_positive_lookbehind';
Naplb: 'naplb';
ScriptRun: 'script_run';
Sr: 'sr';
AtomicScriptRun: 'atomic_script_run';
Asr: 'asr';
Atomic: 'atomic';
ScanSubstring: 'scan_substring';
Scs: 'scs';

// The short aliases 'sc', 'scx' and 'bc' are not tokens: they would swallow the letters after the
// escapes \s and \b, e.g., in \sc, and names are sequences of letters anyway.
BuiltinName
    : 'General_Category'
    | 'gc'
    | 'Script'
    | 'Script_Extensions'
    | 'Bidi_Class'
    | 'Alphabetic'
    | 'Alpha'
    | 'ASCII'
    | 'ASCII_Hex_Digit'
    | 'Assigned'
    | 'Any'
    | 'Bidi_Control'
    | 'Case_Ignorable'
    | 'Cased'
    | 'Changes_When_Casefolded'
    | 'Changes_When_Casemapped'
    | 'Dash'
    | 'Default_Ignorable_Code_Point'
    | 'Deprecated'
    | 'Diacritic'
    | 'Extender'
    | 'Grapheme_Base'
    | 'Grapheme_Extend'
    | 'Hex_Digit'
    | 'ID_Continue'
    | 'ID_Start'
    | 'Join_Control'
    | 'Lowercase'
    | 'Math'
    | 'Noncharacter_Code_Point'
    | 'Pattern_Syntax'
    | 'Pattern_White_Space'
    | 'Quotation_Mark'
    | 'Soft_Dotted'
    | 'Terminal_Punctuation'
    | 'Unified_Ideograph'
    | 'Uppercase'
    | 'White_Space'
    | 'XID_Continue'
    | 'XID_Start'
    | 'Lu'
    | 'Ll'
    | 'Lt'
    | 'Lm'
    | 'Lo'
    | 'Mn'
    | 'Mc'
    | 'Me'
    | 'Nd'
    | 'Nl'
    | 'No'
    | 'Pc'
    | 'Pd'
    | 'Ps'
    | 'Pe'
    | 'Pi'
    | 'Pf'
    | 'Po'
    | 'Sm'
    | 'Sc'
    | 'Sk'
    | 'So'
    | 'Zs'
    | 'Zl'
    | 'Zp'
    | 'Cc'
    | 'Cf'
    | 'Cs'
    | 'Co'
    | 'Cn'
    | 'Greek'
    | 'Latin'
    | 'Cyrillic'
    | 'Han'
    | 'Hiragana'
    | 'Katakana'
    | 'Yes'
    | 'No'
    | 'Xan'
    | 'Xps'
    | 'Xsp'
    | 'Xwd'
    | 'Xuc'
    | 'Xs'
    ;

Ml
    : 'm'
    ;

Nl
    : 'n'
    ;

Ol
    : 'o'
    ;

Pl
    : 'p'
    ;

Ql
    : 'q'
    ;

Rl
    : 'r'
    ;

Sl
    : 's'
    ;

Tl
    : 't'
    ;

Ul
    : 'u'
    ;

Vl
    : 'v'
    ;

Wl
    : 'w'
    ;

Xl
    : 'x'
    ;

Yl
    : 'y'
    ;

Zl
    : 'z'
    ;

D0
    : '0'
    ;

D1
    : '1'
    ;

D2
    : '2'
    ;

D3
    : '3'
    ;

D4
    : '4'
    ;

D5
    : '5'
    ;

D6
    : '6'
    ;

D7
    : '7'
    ;

D8
    : '8'
    ;

D9
    : '9'
    ;

Blank
    : [ \t]
    ;

OTHER
    : .
    ;
