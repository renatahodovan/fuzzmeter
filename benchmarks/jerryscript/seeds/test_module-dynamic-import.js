function check_syntax_error(code)
{
  try {
    eval(code);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

check_syntax_error("import('a.mjs',4)");
check_syntax_error("(import('a.mjs',4))");
check_syntax_error("(import 'a.mjs')");
