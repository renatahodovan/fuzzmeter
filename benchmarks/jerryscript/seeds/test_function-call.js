function check_syntax_error (code)
{
  try {
    eval (code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

function f(...a)
{
  return a.length
}

check_syntax_error ("f(,)")
check_syntax_error ("f(,1)")
check_syntax_error ("f(1,,)")
check_syntax_error ("f(1,,2)")

void (f(10) === 1)
void (f(10,) === 1)
void (f(10,11) === 2)
void (f(10,11,) === 2)
