var local = 0;

switch(0) { /* This switch forces a pre-scanner run. */
default:

  function f(a = (5, local = 6),
             b = ((5 + function(a = 6) { return a }() * 3)),
             c,
             d = true ? 1 : 2)
  {
    return "" + a + ", " + b + ", " + c + ", " + d;
  }

  void (f() === "6, 23, undefined, 1");
  void (local === 6);

  var obj = {
    f: function(a = [10,,20],
                b,
                c = Math.cos(0),
                d)
    {
      return "" + a + ", " + b + ", " + c + ", " + d;
    }
  };

  void (obj.f() === "10,,20, undefined, 1, undefined");

  function g(a, b = (local = 7)) { }

  local = 0;
  g();
  void (local === 7);

  local = 0;
  g(0);
  void (local === 7);

  local = 0;
  g(0, undefined);
  void (local === 7);

  local = 0;
  g(0, null);
  void (local === 0);

  local = 0;
  g(0, false);
  void (local === 0);
  break;
}

function CheckSyntaxError(str)
{
  try {
    eval(str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

CheckSyntaxError('function x(a += 5) {}');
CheckSyntaxError('function x(a =, b) {}');
CheckSyntaxError('function x(a = (b) {}');
CheckSyntaxError('function x(a, a = 5) {}');
CheckSyntaxError('function x(a = 5, a) {}');

// Pre-scanner tests.
var str = "a = 5, b, c = function() { for (var a = 0; a < 4; a++) ; return a; } ()"

var f = new Function (str, str);
f();

var f = new Function (str, "return (a + c) * (b == undefined ? 1 : 0)");
void (f() == 9);

function duplicatedArg (a = c, b = d, c) {
  void (a === 1);
  void (b === 2);
  void (c === 3);
}

duplicatedArg(1, 2, 3);
