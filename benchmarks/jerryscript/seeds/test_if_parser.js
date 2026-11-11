function test_parse_error (txt) {
  try {
    eval (txt)
    void (false)
  } catch (e){
    void (e instanceof SyntaxError)
  }
}

var if1=
"if (false)() void ('t')" +
"else void ('f')"
test_parse_error (if1)

test_parse_error ("if (true)() { void ('t') }")
test_parse_error ("if {} (true) void ('t')")
test_parse_error ("if (true false) void ('t')")
test_parse_error ("if (true && || false) void ('t')")
test_parse_error ("if (&& true) void ('t')")
test_parse_error ("if (true ||) void ('t')")
test_parse_error ("if (true && {false || true}) void ('t')")

var elseif1 =
"if (false) void ('if statement') " +
"elseif (false) void ('else if statement') " +
"else void ('else statement') "
test_parse_error (elseif1);

var elseif2 =
"if (false) void ('if statement') " +
"elif (false) void ('else if statement') " +
"else void ('else statement') "
test_parse_error (elseif2)

var elseif3 =
"if (false) void ('if statement') " +
"else (false) void ('else if statement') " +
"else void ('else statement') "
test_parse_error (elseif3)
