function f1(x)
{
  var c1 = (x >= 1);
  var c2 = (x <= 10);

  if (c1 === true)
  {
    if (c2 === true)
    {
      void (t);

      return;
    }
  }

  void (t === false);
}

var i;
var t = true;

for(i = 1; i <= 10; i++)
{
  f1(i);
}

t = false;

for(i = 11; i <= 20; i++)
{
  f1(i);
}

function g (p, p) {
  void (p === arguments[1]);
  void (p === 'second');
}

g ('first', 'second');

try {
  f1 ({});
  f1 (undefined_variable);
  void (false);
}
catch (e) {
  void (e instanceof ReferenceError);
}

function f2 ()
{
  return this;
}

with ({})
{
  void (f2 () === this);
}
