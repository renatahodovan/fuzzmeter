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
BigOctalIntegerLiteral   : '0' [oO] [0-7] [_0-7]* 'n';
BigBinaryIntegerLiteral  : '0' [bB] [01] [_01]* 'n';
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
    | 'FinalizationRegistry'
    | 'Error'
    | 'EvalError'
    | 'Float32Array'
    | 'Float64Array'
    | 'Function'
    | 'InternalError'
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
    | 'any'
    | 'apply'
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
    | 'cbrt'
    | 'ceil'
    | 'charAt'
    | 'charCodeAt'
    | 'columnNumber'
    | 'clear'
    | 'clz32'
    | 'codePointAt'
    | 'compareExchange'
    | 'compile'
    | 'concat'
    | 'cause'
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
    | 'done'
    | 'dotAll'
    | 'encodeURI'
    | 'encodeURIComponent'
    | 'endsWith'
    | 'errors'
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
    | 'findLast'
    | 'findLastIndex'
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
    | 'fromBase64'
    | 'fromHex'
    | 'fround'
    | 'gc'
    | 'get'
    | 'getBigInt64'
    | 'getBigUint64'
    | 'getDate'
    | 'getDay'
    | 'getFloat32'
    | 'getFloat64'
    | 'getFloat16'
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
    | 'getOrInsert'
    | 'getOrInsertComputed'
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
    | 'groups'
    | 'global'
    | 'globalThis'
    | 'has'
    | 'hasInstance'
    | 'hasIndices'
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
    | 'isRawJSON'
    | 'isView'
    | 'isWellFormed'
    | 'iterator'
    | 'join'
    | 'keyFor'
    | 'keys'
    | 'lastIndexOf'
    | 'length'
    | 'fileName'
    | 'load'
    | 'localeCompare'
    | 'lineNumber'
    | 'log'
    | 'log10'
    | 'log1p'
    | 'log2'
    | 'map'
    | 'match'
    | 'matchAll'
    | 'max'
    | 'message'
    | 'maxByteLength'
    | 'min'
    | 'multiline'
    | 'name'
    | 'next'
    | 'notify'
    | 'now'
    | 'of'
    | 'ownKeys'
    | 'indices'
    | 'padEnd'
    | 'padStart'
    | 'parse'
    | 'parseFloat'
    | 'parseInt'
    | 'pop'
    | 'pow'
    | 'preventExtensions'
    | 'print'
    | 'pause'
    | 'propertyIsEnumerable'
    | 'prototype'
    | 'push'
    | 'race'
    | 'random'
    | 'raw'
    | 'register'
    | 'reduce'
    | 'reduceRight'
    | 'reject'
    | 'repeat'
    | 'replace'
    | 'replaceAll'
    | 'resolve'
    | 'rawJSON'
    | 'revoke'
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
    | 'setFloat16'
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
    | 'setFromBase64'
    | 'setFromHex'
    | 'setYear'
    | 'shift'
    | 'sign'
    | 'sin'
    | 'sinh'
    | 'slice'
    | 'some'
    | 'sort'
    | 'stack'
    | 'source'
    | 'species'
    | 'splice'
    | 'split'
    | 'sumPrecise'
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
    | 'toBase64'
    | 'toHex'
    | 'toTimeString'
    | 'toUTCString'
    | 'toUpperCase'
    | 'toReversed'
    | 'toSorted'
    | 'toSpliced'
    | 'toWellFormed'
    | 'transfer'
    | 'transferToFixedLength'
    | 'trim'
    | 'unregister'
    | 'trimEnd'
    | 'trimLeft'
    | 'trimRight'
    | 'trimStart'
    | 'trunc'
    | 'undefined'
    | 'unescape'
    | 'unicode'
    | 'unicodeSets'
    | 'unscopables'
    | 'unshift'
    | 'valueOf'
    | 'values'
    | 'wait'
    | 'xor'
    | 'withResolvers'
    | 'anchor'
    | 'and'
    | 'big'
    | 'bind'
    | 'blink'
    | 'bold'
    | 'buffer'
    | 'byteLength'
    | 'byteOffset'
    | 'call'
    | 'description'
    | 'detached'
    | 'difference'
    | 'drop'
    | 'fixed'
    | 'fontcolor'
    | 'fontsize'
    | 'groupBy'
    | 'grow'
    | 'growable'
    | 'intersection'
    | 'italics'
    | 'link'
    | 'normalize'
    | 'or'
    | 'resizable'
    | 'resize'
    | 'small'
    | 'strike'
    | 'subarray'
    | 'sup'
    | 'symmetricDifference'
    | 'take'
    | 'toArray'
    | 'union'
    | 'chdir'
    | 'clearerr'
    | 'clearTimeout'
    | 'close'
    | 'dup'
    | 'dup2'
    | 'eof'
    | 'err'
    | 'error'
    | 'evalScript'
    | 'exit'
    | 'fdopen'
    | 'fileno'
    | 'flush'
    | 'getByte'
    | 'getcwd'
    | 'getenviron'
    | 'getenv'
    | 'getpid'
    | 'getline'
    | 'isatty'
    | 'kill'
    | 'lstat'
    | 'loadFile'
    | 'loadScript'
    | 'mkdir'
    | 'open'
    | 'out'
    | 'parseExtJSON'
    | 'pipe'
    | 'platform'
    | 'popen'
    | 'printf'
    | 'puts'
    | 'putByte'
    | 'read'
    | 'readAsString'
    | 'readlink'
    | 'readdir'
    | 'realpath'
    | 'remove'
    | 'rename'
    | 'seek'
    | 'setReadHandler'
    | 'setTimeout'
    | 'setWriteHandler'
    | 'setenv'
    | 'signal'
    | 'sleep'
    | 'sleepAsync'
    | 'sprintf'
    | 'stat'
    | 'strerror'
    | 'symlink'
    | 'tell'
    | 'tello'
    | 'tmpfile'
    | 'ttyGetWinSize'
    | 'ttySetRaw'
    | 'unsetenv'
    | 'urlGet'
    | 'utimes'
    | 'waitpid'
    | 'write'
    | 'Worker'
    | '__loadScript'
    | '__printObject'
    | 'console'
    | 'os'
    | 'performance'
    | 'scriptArgs'
    | 'std'
    | 'EACCES'
    | 'EBADF'
    | 'EBUSY'
    | 'EEXIST'
    | 'EINVAL'
    | 'EIO'
    | 'ENOENT'
    | 'ENOSPC'
    | 'ENOSYS'
    | 'EPERM'
    | 'EPIPE'
    | 'SEEK_CUR'
    | 'SEEK_END'
    | 'SEEK_SET'
    | 'O_RDONLY'
    | 'O_WRONLY'
    | 'O_RDWR'
    | 'O_APPEND'
    | 'O_CREAT'
    | 'O_EXCL'
    | 'O_TRUNC'
    | 'O_BINARY'
    | 'O_TEXT'
    | 'SIGABRT'
    | 'SIGALRM'
    | 'SIGCHLD'
    | 'SIGCONT'
    | 'SIGFPE'
    | 'SIGILL'
    | 'SIGINT'
    | 'SIGPIPE'
    | 'SIGQUIT'
    | 'SIGSEGV'
    | 'SIGSTOP'
    | 'SIGTERM'
    | 'SIGTSTP'
    | 'SIGTTIN'
    | 'SIGTTOU'
    | 'SIGUSR1'
    | 'SIGUSR2'
    | 'S_IFBLK'
    | 'S_IFCHR'
    | 'S_IFDIR'
    | 'S_IFIFO'
    | 'S_IFLNK'
    | 'S_IFMT'
    | 'S_IFREG'
    | 'S_IFSOCK'
    | 'S_ISGID'
    | 'S_ISUID'
    | 'WNOHANG'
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

fragment IdentifierPart:
    IdentifierStart
    | [\p{Mn}]
    | [\p{Nd}]
    | [\p{Pc}]
    | '\u200C'
    | '\u200D'
    | '\\' UnicodeEscapeSequence
;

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
