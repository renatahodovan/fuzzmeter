// $antlr-format alignTrailingComments true, columnLimit 150, maxEmptyLinesToKeep 1, reflowComments false, useTab false
// $antlr-format allowShortRulesOnASingleLine true, allowShortBlocksOnASingleLine true, minEmptyLines 0, alignSemicolons ownLine
// $antlr-format alignColons trailing, singleLineOverrulesHangingColon true, alignLexerCommands true, alignLabels true, alignTrailers true

lexer grammar LuaLexer;

options {
    superClass = LuaLexerBase;
}

// Insert here @header for lexer.

SEMI : ';';
EQ   : '=';

BREAK    : 'break';
GLOBAL   : 'global';
GOTO     : 'goto';
DO       : 'do';
END      : 'end';
WHILE    : 'while';
REPEAT   : 'repeat';
UNTIL    : 'until';
IF       : 'if';
THEN     : 'then';
ELSEIF   : 'elseif';
ELSE     : 'else';
FOR      : 'for';
COMMA    : ',';
IN       : 'in';
FUNCTION : 'function';
LOCAL    : 'local';
LT       : '<';
GT       : '>';
RETURN   : 'return';
CC       : '::';
NIL      : 'nil';
FALSE    : 'false';
TRUE     : 'true';
DOT      : '.';
SQUIG    : '~';
MINUS    : '-';
POUND    : '#';
OP       : '(';
CP       : ')';
NOT      : 'not';
LL       : '<<';
GG       : '>>';
AMP      : '&';
SS       : '//';
PER      : '%';
COL      : ':';
LE       : '<=';
GE       : '>=';
AND      : 'and';
OR       : 'or';
PLUS     : '+';
STAR     : '*';
OCU      : '{';
CCU      : '}';
OB       : '[';
CB       : ']';
EE       : '==';
DD       : '..';
PIPE     : '|';
CARET    : '^';
SLASH    : '/';
DDD      : '...';
SQEQ     : '~=';

NAME:
    '_G'
    | '_VERSION'
    | 'assert'
    | 'collectgarbage'
    | 'dofile'
    | 'error'
    | 'getmetatable'
    | 'ipairs'
    | 'load'
    | 'loadfile'
    | 'next'
    | 'pairs'
    | 'pcall'
    | 'print'
    | 'rawequal'
    | 'rawget'
    | 'rawlen'
    | 'rawset'
    | 'select'
    | 'setmetatable'
    | 'tonumber'
    | 'tostring'
    | 'type'
    | 'warn'
    | 'xpcall'
    | 'coroutine'
    | 'close'
    | 'create'
    | 'isyieldable'
    | 'resume'
    | 'running'
    | 'status'
    | 'wrap'
    | 'yield'
    | 'package'
    | 'config'
    | 'cpath'
    | 'loaded'
    | 'path'
    | 'preload'
    | 'searchers'
    | 'searchpath'
    | 'loadlib'
    | 'require'
    | 'string'
    | 'byte'
    | 'char'
    | 'dump'
    | 'find'
    | 'format'
    | 'gmatch'
    | 'gsub'
    | 'len'
    | 'lower'
    | 'match'
    | 'pack'
    | 'packsize'
    | 'rep'
    | 'reverse'
    | 'sub'
    | 'unpack'
    | 'upper'
    | 'utf8'
    | 'charpattern'
    | 'codes'
    | 'codepoint'
    | 'offset'
    | 'table'
    | 'concat'
    | 'insert'
    | 'move'
    | 'remove'
    | 'sort'
    | 'math'
    | 'abs'
    | 'acos'
    | 'asin'
    | 'atan'
    | 'ceil'
    | 'cos'
    | 'deg'
    | 'exp'
    | 'floor'
    | 'fmod'
    | 'huge'
    | 'log'
    | 'max'
    | 'maxinteger'
    | 'min'
    | 'mininteger'
    | 'modf'
    | 'pi'
    | 'rad'
    | 'random'
    | 'randomseed'
    | 'sin'
    | 'sqrt'
    | 'tan'
    | 'tointeger'
    | 'ult'
    | 'io'
    | 'flush'
    | 'input'
    | 'lines'
    | 'open'
    | 'output'
    | 'popen'
    | 'read'
    | 'tmpfile'
    | 'write'
    | 'os'
    | 'clock'
    | 'date'
    | 'difftime'
    | 'execute'
    | 'exit'
    | 'getenv'
    | 'rename'
    | 'setlocale'
    | 'time'
    | 'tmpname'
    | 'debug'
    | 'gethook'
    | 'getinfo'
    | 'getlocal'
    | 'getregistry'
    | 'getupvalue'
    | 'getuservalue'
    | 'sethook'
    | 'setlocal'
    | 'setupvalue'
    | 'setuservalue'
    | 'traceback'
    | 'upvalueid'
    | 'upvaluejoin'
    | 'remove'
    | [a-zA-Z_][a-zA-Z_0-9]*
;

NORMALSTRING: '"' ( EscapeSequence | ~('\\' | '"' | '\r' | '\n'))* '"';

CHARSTRING: '\'' ( EscapeSequence | ~('\'' | '\\' | '\r' | '\n'))* '\'';

LONGSTRING: '[' NESTED_STR ']';

fragment NESTED_STR: '=' NESTED_STR '=' | '[' .*? ']';

INT: Digit+;

HEX: '0' [xX] HexDigit+;

FLOAT:
    Digit+ '.' { self._input.LA(1) != ord('.') }? Digit* ExponentPart?
    | '.' Digit+ ExponentPart?
    | Digit+ ExponentPart
;

HEX_FLOAT:
    '0' [xX] HexDigit+ '.' { self._input.LA(1) != ord('.') }? HexDigit* HexExponentPart?
    | '0' [xX] '.' HexDigit+ HexExponentPart?
    | '0' [xX] HexDigit+ HexExponentPart
;

fragment ExponentPart: [eE] [+-]? Digit+;

fragment HexExponentPart: [pP] [+-]? Digit+;

fragment EscapeSequence:
    '\\' [abfnrtvz"'\\]
    | '\\' '\r'? '\n'
    | '\\' 'z' [ \t\r\n\u000B\u000C]*
    | DecimalEscape
    | HexEscape
    | UtfEscape
;

fragment DecimalEscape: '\\' Digit | '\\' Digit Digit | '\\' [0-2] Digit Digit;

fragment HexEscape: '\\' 'x' HexDigit HexDigit;

fragment UtfEscape: '\\' 'u{' HexDigit+ '}';

fragment Digit: [0-9];

fragment HexDigit: [0-9a-fA-F];

fragment SingleLineInputCharacter: ~[\r\n\u0085\u2028\u2029];

COMMENT: '--' { self.HandleComment(); } -> channel(HIDDEN);

WS: [ \t\u000B\u000C\r]+ -> channel(HIDDEN);

NL: [\n] -> channel(2);

SHEBANG: '#' { self.IsLine1Col0() }? '!'? SingleLineInputCharacter* -> channel(HIDDEN);
