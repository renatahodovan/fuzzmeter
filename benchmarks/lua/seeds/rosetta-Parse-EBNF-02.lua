local ebnfs = {
    '"a" {\n' ..
    '    a = "a1" ( "a2" | "a3" ) { "a4" } [ "a5" ] "a6" ;\n' ..
    '} "z" ',

    '{\n' ..
    '    expr = term { plus term } .\n' ..
    '    term = factor { times factor } .\n' ..
    '    factor = number | \'(\' expr \')\' .\n' ..
    ' \n' ..
    '    plus = "+" | "-" .\n' ..
    '    times = "*" | "/" .\n' ..
    ' \n' ..
    '    number = digit { digit } .\n' ..
    '    digit = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" .\n' ..
    '}',

    'a = "1"',
    '{ a = "1" ;',
    '{ hello world = "1"; }',
    '{ foo = bar . }'
}
