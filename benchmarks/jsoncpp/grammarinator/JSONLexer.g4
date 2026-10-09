// Lexer rules for the relaxed JSON dialect accepted by json_raw.cpp.
lexer grammar JSONLexer;

LBRACE
    : '{'
    ;

RBRACE
    : '}'
    ;

LBRACK
    : '['
    ;

RBRACK
    : ']'
    ;

COMMA
    : ','
    ;

COLON
    : ':'
    ;

TRUE
    : 'true'
    ;

FALSE
    : 'false'
    ;

NULL
    : 'null'
    ;

STRING
    : '"' (ESC | SAFECODEPOINT)* '"'
    ;

SINGLE_QUOTED_STRING
    : '\'' (ESC | SINGLE_QUOTED_SAFECODEPOINT)* '\''
    ;

fragment ESC
    : '\\' (["\\/bfnrt] | UNICODE)
    ;

fragment UNICODE
    : 'u' HEX HEX HEX HEX
    ;

fragment HEX
    : [0-9a-fA-F]
    ;

fragment SAFECODEPOINT
    : ~ ["\\\u0000-\u001F]
    ;

fragment SINGLE_QUOTED_SAFECODEPOINT
    : ~ ['\\\u0000-\u001F]
    ;

SPECIAL_FLOAT
    : 'NaN'
    | [+-]? 'Infinity'
    ;

NUMBER
    : '-'? INT ('.' [0-9]*)? EXP?
    ;

fragment INT
    // json_raw.cpp's tokenizer accepts leading zeroes.
    : [0-9]+
    ;

fragment EXP
    // The parser accepts leading zeroes in exponents, but requires a digit.
    : [Ee] [+-]? [0-9]+
    ;

LINE_COMMENT
    : '//' ~[\r\n]* -> skip
    ;

BLOCK_COMMENT
    : '/*' .*? '*/' -> skip
    ;

BOM
    : '\uFEFF'
    ;

WS
    : [ \t\n\r]+ -> skip
    ;
