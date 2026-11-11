function check_syntax_error (script)
{
  try
  {
    eval (script);
    void (false);
  }
  catch (e)
  {
    void (e instanceof SyntaxError);
  }
}

check_syntax_error ('{');
check_syntax_error ('}');
check_syntax_error ('[');
check_syntax_error (']');
check_syntax_error ('(');
check_syntax_error (')');

check_syntax_error ('function f (');
check_syntax_error ('function f ()');
check_syntax_error ('function f () {');
check_syntax_error ('function f () }');
check_syntax_error ('function f ({) }');
check_syntax_error ('function f { }');
check_syntax_error ('function f {');
check_syntax_error ('function f }');

check_syntax_error ('a = [[];');

check_syntax_error ('a = {;');
check_syntax_error ('a = };');
check_syntax_error ('a = {{};');

check_syntax_error ('a = {get q {} };');
check_syntax_error ('a = {get q ( {} };');
check_syntax_error ('a = {get q ) {} };');
check_syntax_error ('a = {get q () };');
check_syntax_error ('a = {get q () { };');
check_syntax_error ('a = {get q () };');
check_syntax_error ('a = {get q () { };');
