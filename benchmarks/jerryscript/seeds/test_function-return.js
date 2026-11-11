function f_empty()
{
  return;
}

function f_42()
{
  return 42;
}

function f_expr()
{
  var a = 5;
  var b = 5;
  return a + b;
}

void (f_expr() === 10);
void (f_42() === 42);
