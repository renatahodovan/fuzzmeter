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

HashBangLine      :                           { self.IsStartOfFile()}? '#!' ~[\r\n\u2028\u2029]*; // only allowed at start
MultiLineComment  : '/*' .*? '*/'             -> channel(HIDDEN);
SingleLineComment : '//' ~[\r\n\u2028\u2029]* -> channel(HIDDEN);
RegularExpressionLiteral:
    '/' RegularExpressionFirstChar RegularExpressionChar* {self.IsRegexPossible()}? '/' IdentifierPart*
;

OpenBracket                : '[';
CloseBracket               : ']';
OpenParen                  : '(';
CloseParen                 : ')';
OpenBrace                  : '{' {self.ProcessOpenBrace();};
TemplateCloseBrace         :     {self.IsInTemplateString()}? '}' -> popMode;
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
ARROW                      : '=>';

/// Null Literals

NullLiteral: 'null';

/// Boolean Literals

BooleanLiteral: 'true' | 'false';

/// Numeric Literals

DecimalLiteral:
    DecimalIntegerLiteral '.' [0-9] [0-9_]* ExponentPart?
    | '.' [0-9] [0-9_]* ExponentPart?
    | DecimalIntegerLiteral ExponentPart?
;

/// Numeric Literals

HexIntegerLiteral    : '0' [xX] [0-9a-fA-F] HexDigit*;
OctalIntegerLiteral  : '0' [0-7]+ {not self.IsStrictMode()}?;
OctalIntegerLiteral2 : '0' [oO] [0-7] [_0-7]*;
BinaryIntegerLiteral : '0' [bB] [01] [_01]*;

BigHexIntegerLiteral     : '0' [xX] [0-9a-fA-F] HexDigit* 'n';
BigHexFloatLiteral       : '0' [xX] [0-9a-fA-F] HexDigit* ('.' HexDigit+)? 'l';
BigOctalIntegerLiteral   : '0' [oO] [0-7] [_0-7]* 'n';
BigBinaryIntegerLiteral  : '0' [bB] [01] [_01]* 'n';
BigDecimalIntegerLiteral : DecimalIntegerLiteral 'n';
BigDecimalLiteral        : DecimalLiteral 'm';
BigFloatLiteral          : DecimalLiteral 'l';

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
    | 'ABORT_ERR'
    | 'AggregateError'
    | 'Array'
    | 'ArrayBuffer'
    | 'Atomics'
    | 'BYTES_PER_ELEMENT'
    | 'BigInt'
    | 'BigInt64Array'
    | 'BigUint64Array'
    | 'Boolean'
    | 'DATA_CLONE_ERR'
    | 'DOMException'
    | 'DOMSTRING_SIZE_ERR'
    | 'DataView'
    | 'Date'
    | 'E'
    | 'EPSILON'
    | 'Error'
    | 'EvalError'
    | 'FinalizationRegistry'
    | 'Float16Array'
    | 'Float32Array'
    | 'Float64Array'
    | 'Function'
    | 'HIERARCHY_REQUEST_ERR'
    | 'INDEX_SIZE_ERR'
    | 'INUSE_ATTRIBUTE_ERR'
    | 'INVALID_ACCESS_ERR'
    | 'INVALID_CHARACTER_ERR'
    | 'INVALID_MODIFICATION_ERR'
    | 'INVALID_NODE_TYPE_ERR'
    | 'INVALID_STATE_ERR'
    | 'Infinity'
    | 'Int16Array'
    | 'Int32Array'
    | 'Int8Array'
    | 'InternalError'
    | 'Iterator'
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
    | 'NAMESPACE_ERR'
    | 'NEGATIVE_INFINITY'
    | 'NETWORK_ERR'
    | 'NOT_FOUND_ERR'
    | 'NOT_SUPPORTED_ERR'
    | 'NO_DATA_ALLOWED_ERR'
    | 'NO_MODIFICATION_ALLOWED_ERR'
    | 'NaN'
    | 'Number'
    | 'Object'
    | 'PI'
    | 'POSITIVE_INFINITY'
    | 'Promise'
    | 'Proxy'
    | 'QUOTA_EXCEEDED_ERR'
    | 'RangeError'
    | 'ReferenceError'
    | 'Reflect'
    | 'RegExp'
    | 'SECURITY_ERR'
    | 'SQRT1_2'
    | 'SQRT2'
    | 'SYNTAX_ERR'
    | 'Set'
    | 'SharedArrayBuffer'
    | 'String'
    | 'Symbol'
    | 'SyntaxError'
    | 'TIMEOUT_ERR'
    | 'TYPE_MISMATCH_ERR'
    | 'TypeError'
    | 'URIError'
    | 'URL_MISMATCH_ERR'
    | 'UTC'
    | 'Uint16Array'
    | 'Uint32Array'
    | 'Uint8Array'
    | 'Uint8ClampedArray'
    | 'VALIDATION_ERR'
    | 'WRONG_DOCUMENT_ERR'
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
    | 'anchor'
    | 'and'
    | 'any'
    | 'apply'
    | 'argv0'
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
    | 'big'
    | 'blink'
    | 'bold'
    | 'captureStackTrace'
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
    | 'console'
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
    | 'difference'
    | 'dotAll'
    | 'drop'
    | 'encodeURI'
    | 'encodeURIComponent'
    | 'endsWith'
    | 'entries'
    | 'escape'
    | 'eval'
    | 'every'
    | 'exchange'
    | 'exec'
    | 'execArgv'
    | 'exp'
    | 'expm1'
    | 'f16round'
    | 'fill'
    | 'filter'
    | 'find'
    | 'findIndex'
    | 'findLast'
    | 'findLastIndex'
    | 'fixed'
    | 'flags'
    | 'flat'
    | 'flatMap'
    | 'floor'
    | 'fontcolor'
    | 'fontsize'
    | 'forEach'
    | 'freeze'
    | 'from'
    | 'fromAsync'
    | 'fromCharCode'
    | 'fromCodePoint'
    | 'fromEntries'
    | 'fround'
    | 'gc'
    | 'get'
    | 'getBigInt64'
    | 'getBigUint64'
    | 'getDate'
    | 'getDay'
    | 'getFloat16'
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
    | 'getOrInsert'
    | 'getOrInsertComputed'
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
    | 'groupBy'
    | 'grow'
    | 'has'
    | 'hasIndices'
    | 'hasInstance'
    | 'hasOwn'
    | 'hasOwnProperty'
    | 'hypot'
    | 'ignoreCase'
    | 'imul'
    | 'includes'
    | 'indexOf'
    | 'intersection'
    | 'is'
    | 'isArray'
    | 'isConcatSpreadable'
    | 'isDisjointFrom'
    | 'isError'
    | 'isExtensible'
    | 'isFinite'
    | 'isFrozen'
    | 'isInteger'
    | 'isLockFree'
    | 'isNaN'
    | 'isPrototypeOf'
    | 'isSafeInteger'
    | 'isSealed'
    | 'isSubsetOf'
    | 'isSupersetOf'
    | 'isView'
    | 'isWellFormed'
    | 'italics'
    | 'iterator'
    | 'join'
    | 'keyFor'
    | 'keys'
    | 'lastIndexOf'
    | 'length'
    | 'link'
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
    | 'navigator'
    | 'normalize'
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
    | 'pause'
    | 'performance'
    | 'pop'
    | 'pow'
    | 'prepareStackTrace'
    | 'preventExtensions'
    | 'print'
    | 'propertyIsEnumerable'
    | 'prototype'
    | 'push'
    | 'queueMicrotask'
    | 'race'
    | 'random'
    | 'raw'
    | 'reduce'
    | 'reduceRight'
    | 'register'
    | 'reject'
    | 'repeat'
    | 'replace'
    | 'replaceAll'
    | 'resize'
    | 'resolve'
    | 'reverse'
    | 'revocable'
    | 'round'
    | 'scriptArgs'
    | 'seal'
    | 'search'
    | 'set'
    | 'setBigInt64'
    | 'setBigUint64'
    | 'setDate'
    | 'setFloat16'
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
    | 'slice'
    | 'small'
    | 'some'
    | 'sort'
    | 'source'
    | 'species'
    | 'splice'
    | 'split'
    | 'sqrt'
    | 'stackTraceLimit'
    | 'startsWith'
    | 'sticky'
    | 'store'
    | 'strike'
    | 'stringify'
    | 'sub'
    | 'substr'
    | 'substring'
    | 'sumPrecise'
    | 'sup'
    | 'symmetricDifference'
    | 'take'
    | 'tan'
    | 'tanh'
    | 'test'
    | 'then'
    | 'timeOrigin'
    | 'toArray'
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
    | 'toReversed'
    | 'toSorted'
    | 'toSpliced'
    | 'toString'
    | 'toStringTag'
    | 'toTimeString'
    | 'toUTCString'
    | 'toUpperCase'
    | 'toWellFormed'
    | 'transfer'
    | 'transferToFixedLength'
    | 'trim'
    | 'trimEnd'
    | 'trimLeft'
    | 'trimRight'
    | 'trimStart'
    | 'trunc'
    | 'undefined'
    | 'unescape'
    | 'unicode'
    | 'unicodeSets'
    | 'union'
    | 'unregister'
    | 'unscopables'
    | 'unshift'
    | 'valueOf'
    | 'values'
    | 'wait'
    | 'withResolvers'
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
    | 'v50'
    ;
/// String Literals
StringLiteral:
    ('"' DoubleStringCharacter* '"' | '\'' SingleStringCharacter* '\'') {self.ProcessStringLiteral();}
;

BackTick: '`' {self.IncreaseTemplateDepth();} -> pushMode(TEMPLATE);

WhiteSpaces: [\t\u000B\u000C\u0020\u00A0]+ -> channel(HIDDEN);

LineTerminator: [\r\n\u2028\u2029] -> channel(HIDDEN);

/// Comments

HtmlComment         : '<!--' .*? '-->'      -> channel(HIDDEN);
CDataComment        : '<![CDATA[' .*? ']]>' -> channel(HIDDEN);
UnexpectedCharacter : .                     -> channel(ERROR);

mode TEMPLATE;

BackTickInside                : '`'  {self.DecreaseTemplateDepth();} -> type(BackTick), popMode;
TemplateStringStartExpression : '${' -> pushMode(DEFAULT_MODE);
TemplateStringAtom            : ~[`];

// Fragment rules

fragment DoubleStringCharacter: ~["\\\r\n] | '\\' EscapeSequence | LineContinuation;

fragment SingleStringCharacter: ~['\\\r\n] | '\\' EscapeSequence | LineContinuation;

fragment EscapeSequence:
    CharacterEscapeSequence
    | '0' // no digit ahead! TODO
    | HexEscapeSequence
    | UnicodeEscapeSequence
    | ExtendedUnicodeEscapeSequence
;

fragment CharacterEscapeSequence: SingleEscapeCharacter | NonEscapeCharacter;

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

fragment HexDigit: [_0-9a-fA-F];

fragment DecimalIntegerLiteral: '0' | [1-9] [0-9_]*;

fragment ExponentPart: [eE] [+-]? [0-9_]+;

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
