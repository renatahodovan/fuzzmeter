/*
 * The MIT License (MIT)
 *
 * Copyright (c) 2014 by Bart Kiers (original author) and Alexandre Vitorelli (contributor -> ported to CSharp)
 * Copyright (c) 2017-2020 by Ivan Kochurkin (Positive Technologies):
    added ECMAScript 6 support, cleared and transformed to the universal grammar.
 * Copyright (c) 2018 by Juan Alvarez (contributor -> ported to Go)
 * Copyright (c) 2019 by Student Main (contributor -> ES2020)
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
 */

// $antlr-format alignTrailingComments true, columnLimit 150, maxEmptyLinesToKeep 1, reflowComments false, useTab false
// $antlr-format allowShortRulesOnASingleLine true, allowShortBlocksOnASingleLine true, minEmptyLines 0, alignSemicolons ownLine
// $antlr-format alignColons trailing, singleLineOverrulesHangingColon true, alignLexerCommands true, alignLabels true, alignTrailers true

lexer grammar JavaScriptLexer;

channels {
    ERROR
}

options {
    superClass = JavaScriptLexerBase;
}

// Insert here @header for C++ lexer.

MultiLineComment  : '/*' .*? '*/'             -> channel(HIDDEN);
SingleLineComment : '//' ~[\r\n\u2028\u2029]* -> channel(HIDDEN);
RegularExpressionLiteral:
    '/' RegularExpressionFirstChar RegularExpressionChar* {self.IsRegexPossible()}? '/' [gimsuy]*
;

OpenBracket                : '[';
CloseBracket               : ']';
OpenParen                  : '(';
CloseParen                 : ')';
OpenBrace                  : '{' {self.ProcessOpenBrace();};
TemplateCloseBrace         :     '}' {self.IsTemplateExpressionEnd()}? {self.ExitTemplateExpression();} -> popMode;
CloseBrace                 : '}' {self.ProcessCloseBrace();};
SemiColon                  : ';';
Comma                      : ',';
Assign                     : '=';
QuestionMark               : '?';
QuestionMarkDot            : '?.';
Colon                      : ':';
Ellipsis                   : '...';
Dot                        : '.';
PlusPlus                   : '++';
MinusMinus                 : '--';
Plus                       : '+';
Minus                      : '-';
BitNot                     : '~';
Not                        : '!';
Multiply                   : '*';
Divide                     : '/';
Modulus                    : '%';
Power                      : '**';
NullCoalesce               : '??';
Hashtag                    : '#';
RightShiftArithmetic       : '>>';
LeftShiftArithmetic        : '<<';
RightShiftLogical          : '>>>';
LessThan                   : '<';
MoreThan                   : '>';
LessThanEquals             : '<=';
GreaterThanEquals          : '>=';
Equals_                    : '==';
NotEquals                  : '!=';
IdentityEquals             : '===';
IdentityNotEquals          : '!==';
BitAnd                     : '&';
BitXOr                     : '^';
BitOr                      : '|';
And                        : '&&';
Or                         : '||';
MultiplyAssign             : '*=';
DivideAssign               : '/=';
ModulusAssign              : '%=';
PlusAssign                 : '+=';
MinusAssign                : '-=';
LeftShiftArithmeticAssign  : '<<=';
RightShiftArithmeticAssign : '>>=';
RightShiftLogicalAssign    : '>>>=';
BitAndAssign               : '&=';
BitXorAssign               : '^=';
BitOrAssign                : '|=';
PowerAssign                : '**=';
NullishCoalescingAssign    : '??=';
LogicalAndAssign           : '&&=';
LogicalOrAssign            : '||=';
ARROW                      : '=>';

/// Null Literals

NullLiteral: 'null';

/// Boolean Literals

BooleanLiteral: 'true' | 'false';

/// Numeric Literals

DecimalLiteral:
    DecimalIntegerLiteral '.' DecimalDigits? ExponentPart?
    | '.' DecimalDigits ExponentPart?
    | DecimalIntegerLiteral ExponentPart?
;

/// Numeric Literals

HexIntegerLiteral    : '0' [xX] [0-9a-fA-F] ('_'? [0-9a-fA-F])*;
OctalIntegerLiteral  : '0' ([0-7]+ | [0-7]* [89] [0-9]*) {not self.IsStrictMode()}?;
OctalIntegerLiteral2 : '0' [oO] [0-7] ('_'? [0-7])*;
BinaryIntegerLiteral : '0' [bB] [01] ('_'? [01])*;

BigHexIntegerLiteral     : '0' [xX] [0-9a-fA-F] ('_'? [0-9a-fA-F])* 'n';
BigOctalIntegerLiteral   : '0' [oO] [0-7] ('_'? [0-7])* 'n';
BigBinaryIntegerLiteral  : '0' [bB] [01] ('_'? [01])* 'n';
BigDecimalIntegerLiteral : DecimalIntegerLiteral 'n';

/// Keywords

Break      : 'break';
Do         : 'do';
Instanceof : 'instanceof';
Typeof     : 'typeof';
Case       : 'case';
Else       : 'else';
New        : 'new';
Var        : 'var';
Catch      : 'catch';
Finally    : 'finally';
Return     : 'return';
Void       : 'void';
Continue   : 'continue';
For        : 'for';
Switch     : 'switch';
While      : 'while';
Debugger   : 'debugger';
Function_  : 'function';
This       : 'this';
With       : 'with';
Default    : 'default';
If         : 'if';
Throw      : 'throw';
Delete     : 'delete';
In         : 'in';
Try        : 'try';
As         : 'as';
From       : 'from';
Of         : 'of';
Yield      : 'yield';
YieldStar  : 'yield' '*';

/// Future Reserved Words

Class   : 'class';
Enum    : 'enum';
Extends : 'extends';
Super   : 'super';
Const   : 'const';
Export  : 'export';
Import  : 'import';

Async : 'async';
Await : 'await';

/// The following tokens are also considered to be FutureReservedWords
/// when parsing strict mode

Implements   : 'implements' {self.IsStrictMode()}?;
StrictLet    : 'let'        {self.IsStrictMode()}?;
NonStrictLet : 'let'        {not self.IsStrictMode()}?;
Private      : 'private'    {self.IsStrictMode()}?;
Public       : 'public'     {self.IsStrictMode()}?;
Interface    : 'interface'  {self.IsStrictMode()}?;
Package      : 'package'    {self.IsStrictMode()}?;
Protected    : 'protected'  {self.IsStrictMode()}?;
Static       : 'static'     {self.IsStrictMode()}?;

/// Identifier Names and Identifiers

Identifier: IdentifierStart IdentifierPart*
    | 'AggregateError'
    | 'Array'
    | 'ArrayBuffer'
    | 'Atomics'
    | 'BYTES_PER_ELEMENT'
    | 'BigInt'
    | 'BigInt64Array'
    | 'BigUint64Array'
    | 'Boolean'
    | 'DataView'
    | 'Date'
    | 'E'
    | 'EPSILON'
    | 'Error'
    | 'EvalError'
    | 'Float32Array'
    | 'Float64Array'
    | 'Function'
    | 'Infinity'
    | 'Int16Array'
    | 'Int32Array'
    | 'Int8Array'
    | 'JSON'
    | 'LN10'
    | 'LN2'
    | 'LOG10E'
    | 'LOG2E'
    | 'MAX_SAFE_INTEGER'
    | 'MAX_VALUE'
    | 'MIN_SAFE_INTEGER'
    | 'MIN_VALUE'
    | 'Map'
    | 'Math'
    | 'NEGATIVE_INFINITY'
    | 'NaN'
    | 'Number'
    | 'Object'
    | 'PI'
    | 'POSITIVE_INFINITY'
    | 'Promise'
    | 'Proxy'
    | 'RangeError'
    | 'ReferenceError'
    | 'Reflect'
    | 'RegExp'
    | 'SQRT1_2'
    | 'SQRT2'
    | 'Set'
    | 'SharedArrayBuffer'
    | 'String'
    | 'Symbol'
    | 'SyntaxError'
    | 'TypeError'
    | 'URIError'
    | 'UTC'
    | 'Uint16Array'
    | 'Uint32Array'
    | 'Uint8Array'
    | 'Uint8ClampedArray'
    | 'WeakMap'
    | 'WeakRef'
    | 'WeakSet'
    | '__defineGetter__'
    | '__defineSetter__'
    | '__lookupGetter__'
    | '__lookupSetter__'
    | '__proto__'
    | 'abs'
    | 'acos'
    | 'acosh'
    | 'add'
    | 'all'
    | 'allSettled'
    | 'and'
    | 'any'
    | 'apply'
    | 'arguments'
    | 'asIntN'
    | 'asUintN'
    | 'asin'
    | 'asinh'
    | 'assign'
    | 'asyncIterator'
    | 'at'
    | 'atan'
    | 'atan2'
    | 'atanh'
    | 'bind'
    | 'buffer'
    | 'byteLength'
    | 'byteOffset'
    | 'call'
    | 'caller'
    | 'cbrt'
    | 'ceil'
    | 'charAt'
    | 'charCodeAt'
    | 'clear'
    | 'clz32'
    | 'codePointAt'
    | 'compareExchange'
    | 'compile'
    | 'concat'
    | 'construct'
    | 'constructor'
    | 'copyWithin'
    | 'cos'
    | 'cosh'
    | 'create'
    | 'decodeURI'
    | 'decodeURIComponent'
    | 'defineProperties'
    | 'defineProperty'
    | 'deleteProperty'
    | 'deref'
    | 'description'
    | 'dotAll'
    | 'encodeURI'
    | 'encodeURIComponent'
    | 'endsWith'
    | 'entries'
    | 'escape'
    | 'eval'
    | 'every'
    | 'exchange'
    | 'exec'
    | 'exp'
    | 'expm1'
    | 'fill'
    | 'filter'
    | 'find'
    | 'findIndex'
    | 'flags'
    | 'flat'
    | 'flatMap'
    | 'floor'
    | 'forEach'
    | 'freeze'
    | 'from'
    | 'fromCharCode'
    | 'fromCodePoint'
    | 'fromEntries'
    | 'fround'
    | 'get'
    | 'getBigInt64'
    | 'getBigUint64'
    | 'getDate'
    | 'getDay'
    | 'getFloat32'
    | 'getFloat64'
    | 'getFullYear'
    | 'getHours'
    | 'getInt16'
    | 'getInt32'
    | 'getInt8'
    | 'getMilliseconds'
    | 'getMinutes'
    | 'getMonth'
    | 'getOwnPropertyDescriptor'
    | 'getOwnPropertyDescriptors'
    | 'getOwnPropertyNames'
    | 'getOwnPropertySymbols'
    | 'getPrototypeOf'
    | 'getSeconds'
    | 'getTime'
    | 'getTimezoneOffset'
    | 'getUTCDate'
    | 'getUTCDay'
    | 'getUTCFullYear'
    | 'getUTCHours'
    | 'getUTCMilliseconds'
    | 'getUTCMinutes'
    | 'getUTCMonth'
    | 'getUTCSeconds'
    | 'getUint16'
    | 'getUint32'
    | 'getUint8'
    | 'getYear'
    | 'global'
    | 'globalThis'
    | 'has'
    | 'hasInstance'
    | 'hasOwn'
    | 'hasOwnProperty'
    | 'hypot'
    | 'ignoreCase'
    | 'imul'
    | 'includes'
    | 'indexOf'
    | 'is'
    | 'isArray'
    | 'isConcatSpreadable'
    | 'isExtensible'
    | 'isFinite'
    | 'isFrozen'
    | 'isInteger'
    | 'isLockFree'
    | 'isNaN'
    | 'isPrototypeOf'
    | 'isSafeInteger'
    | 'isSealed'
    | 'isView'
    | 'iterator'
    | 'join'
    | 'keyFor'
    | 'keys'
    | 'lastIndexOf'
    | 'length'
    | 'load'
    | 'localeCompare'
    | 'log'
    | 'log10'
    | 'log1p'
    | 'log2'
    | 'map'
    | 'match'
    | 'matchAll'
    | 'max'
    | 'message'
    | 'min'
    | 'multiline'
    | 'name'
    | 'next'
    | 'notify'
    | 'now'
    | 'of'
    | 'or'
    | 'ownKeys'
    | 'padEnd'
    | 'padStart'
    | 'parse'
    | 'parseFloat'
    | 'parseInt'
    | 'pop'
    | 'pow'
    | 'preventExtensions'
    | 'propertyIsEnumerable'
    | 'prototype'
    | 'push'
    | 'race'
    | 'random'
    | 'raw'
    | 'reduce'
    | 'reduceRight'
    | 'reject'
    | 'repeat'
    | 'replace'
    | 'replaceAll'
    | 'resolve'
    | 'reverse'
    | 'revocable'
    | 'round'
    | 'seal'
    | 'search'
    | 'set'
    | 'setBigInt64'
    | 'setBigUint64'
    | 'setDate'
    | 'setFloat32'
    | 'setFloat64'
    | 'setFullYear'
    | 'setHours'
    | 'setInt16'
    | 'setInt32'
    | 'setInt8'
    | 'setMilliseconds'
    | 'setMinutes'
    | 'setMonth'
    | 'setPrototypeOf'
    | 'setSeconds'
    | 'setTime'
    | 'setUTCDate'
    | 'setUTCFullYear'
    | 'setUTCHours'
    | 'setUTCMilliseconds'
    | 'setUTCMinutes'
    | 'setUTCMonth'
    | 'setUTCSeconds'
    | 'setUint16'
    | 'setUint32'
    | 'setUint8'
    | 'setYear'
    | 'shift'
    | 'sign'
    | 'sin'
    | 'sinh'
    | 'size'
    | 'slice'
    | 'some'
    | 'sort'
    | 'source'
    | 'species'
    | 'splice'
    | 'split'
    | 'sqrt'
    | 'startsWith'
    | 'sticky'
    | 'store'
    | 'stringify'
    | 'sub'
    | 'substr'
    | 'substring'
    | 'tan'
    | 'tanh'
    | 'test'
    | 'then'
    | 'toDateString'
    | 'toExponential'
    | 'toFixed'
    | 'toGMTString'
    | 'toISOString'
    | 'toJSON'
    | 'toLocaleDateString'
    | 'toLocaleLowerCase'
    | 'toLocaleString'
    | 'toLocaleTimeString'
    | 'toLocaleUpperCase'
    | 'toLowerCase'
    | 'toPrecision'
    | 'toPrimitive'
    | 'toString'
    | 'toStringTag'
    | 'toTimeString'
    | 'toUTCString'
    | 'toUpperCase'
    | 'trim'
    | 'trimEnd'
    | 'trimLeft'
    | 'trimRight'
    | 'trimStart'
    | 'trunc'
    | 'undefined'
    | 'unescape'
    | 'unicode'
    | 'unscopables'
    | 'unshift'
    | 'valueOf'
    | 'values'
    | 'wait'
    | 'xor'
    | 'v0'
    | 'v1'
    | 'v2'
    | 'v3'
    | 'v4'
    | 'v5'
    | 'v6'
    | 'v7'
    | 'v8'
    | 'v9'
    | 'v10'
    | 'v11'
    | 'v12'
    | 'v13'
    | 'v14'
    | 'v15'
    | 'v16'
    | 'v17'
    | 'v18'
    | 'v19'
    | 'v20'
    | 'v21'
    | 'v22'
    | 'v23'
    | 'v24'
    | 'v25'
    | 'v26'
    | 'v27'
    | 'v28'
    | 'v29'
    | 'v30'
    | 'v31'
    | 'v32'
    | 'v33'
    | 'v34'
    | 'v35'
    | 'v36'
    | 'v37'
    | 'v38'
    | 'v39'
    | 'v40'
    | 'v41'
    | 'v42'
    | 'v43'
    | 'v44'
    | 'v45'
    | 'v46'
    | 'v47'
    | 'v48'
    | 'v49'
    | 'v50';

// A private name is a single token: no whitespace may separate '#' from the name.
PrivateIdentifier: '#' Identifier;

/// String Literals
StringLiteral:
    ('"' DoubleStringCharacter* '"' | '\'' SingleStringCharacter* '\'') {self.ProcessStringLiteral();}
;

BackTick: '`' {self.IncreaseTemplateDepth();} -> pushMode(TEMPLATE);

WhiteSpaces: [\t\u000B\u000C\u0020\u00A0]+ -> channel(HIDDEN);

LineTerminator: [\r\n\u2028\u2029] -> channel(HIDDEN);

/// Comments

UnexpectedCharacter : .                     -> channel(ERROR);

mode TEMPLATE;

BackTickInside                : '`'  {self.DecreaseTemplateDepth();} -> type(BackTick), popMode;
TemplateStringStartExpression : '${' {self.EnterTemplateExpression();} -> pushMode(DEFAULT_MODE);
TemplateStringAtom            : '\\' ('u' HexDigit HexDigit HexDigit HexDigit | 'u' '{' HexDigit+ '}' | 'x' HexDigit HexDigit | .) | ~[`\\];

// Fragment rules

fragment DoubleStringCharacter: ~["\\\r\n] | '\\' EscapeSequence | LineContinuation;

fragment SingleStringCharacter: ~['\\\r\n] | '\\' EscapeSequence | LineContinuation;

fragment EscapeSequence:
    CharacterEscapeSequence
    | '0' // no digit ahead! TODO
    | LegacyOctalEscapeSequence
    | NonOctalDecimalEscapeSequence
    | HexEscapeSequence
    | UnicodeEscapeSequence
    | ExtendedUnicodeEscapeSequence
;

fragment CharacterEscapeSequence: SingleEscapeCharacter | NonEscapeCharacter;

fragment LegacyOctalEscapeSequence: [0-3] [0-7] [0-7]? | [4-7] [0-7]? | '0' [0-7];

fragment NonOctalDecimalEscapeSequence: [89];

fragment HexEscapeSequence: 'x' HexDigit HexDigit;

fragment UnicodeEscapeSequence:
    'u' HexDigit HexDigit HexDigit HexDigit
    | 'u' '{' HexDigit HexDigit+ '}'
;

fragment ExtendedUnicodeEscapeSequence: 'u' '{' HexDigit+ '}';

fragment SingleEscapeCharacter: ['"\\bfnrtv];

fragment NonEscapeCharacter: ~['"\\bfnrtv0-9xu\r\n];

fragment EscapeCharacter: SingleEscapeCharacter | [0-9] | [xu];

fragment LineContinuation: '\\' [\r\n\u2028\u2029]+;

fragment HexDigit: [0-9a-fA-F];

fragment DecimalIntegerLiteral: '0' | [1-9] ('_'? [0-9])*;

fragment DecimalDigits: [0-9] ('_'? [0-9])*;

fragment ExponentPart: [eE] [+-]? DecimalDigits;

fragment IdentifierPart: IdentifierStart | [\p{Mn}] | [\p{Nd}] | [\p{Pc}] | '\u200C' | '\u200D';

fragment IdentifierStart: [\p{L}] | [$_] | '\\' UnicodeEscapeSequence;

fragment RegularExpressionFirstChar:
    ~[*\r\n\u2028\u2029\\/[]
    | RegularExpressionBackslashSequence
    | '[' RegularExpressionClassChar* ']'
;

fragment RegularExpressionChar:
    ~[\r\n\u2028\u2029\\/[]
    | RegularExpressionBackslashSequence
    | '[' RegularExpressionClassChar* ']'
;

fragment RegularExpressionClassChar: ~[\r\n\u2028\u2029\]\\] | RegularExpressionBackslashSequence;

fragment RegularExpressionBackslashSequence: '\\' ~[\r\n\u2028\u2029];
