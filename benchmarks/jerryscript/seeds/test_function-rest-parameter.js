function CheckSyntaxError (str)
{
  try {
    eval (str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }

  /* force the pre-scanner */
  try {
    eval ('switch (1) { default: ' + str + '}');
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

CheckSyntaxError ('function x (a, b, ...c, d) {}');
CheckSyntaxError ('function x (... c = 5) {}');
CheckSyntaxError ('function x (...) {}');
CheckSyntaxError ('function x (a, a, ...a) {}');
CheckSyntaxError ('"use strict" function x (...arguments) {}');
CheckSyntaxError ('var o = { set e (...args) { } }');

rest_params = ['hello', true, 7, {}, [], function () {}];

function f (x, y, ...a) {
  for (var i = 0; i < a.length; i++) {
    void (a[i] == rest_params[i]);
  }
  return (x + y) * a.length;
}

void (f (1, 2, rest_params[0], rest_params[1], rest_params[2]) === 9);
void (f.length === 2);

function g (...a) {
  return a.reduce (function (accumulator, currentValue) { return accumulator + currentValue });
}

void (g (1, 2, 3, 4) === 10);

function h (...arguments) {
  return arguments.length;
}

void (h (1, 2, 3, 4) === 4);

function f2 (a = 1, b = 1, c = 1, ...d) {
  void (JSON.stringify (d) === '[]');
  return a + b + c;
}

void (f2 () === 3);
void (f2 (2) === 4);
void (f2 (2, 3) === 6);
void (f2 (2, 3, 4) === 9);

function g2 (a = 5, b = a + 1, ...c) {
  return a + b + c.length;
}

void (g2 () === 11);
void (g2 (1) === 3);
void (g2 (1, 2) === 3);
void (g2 (1, 2, 3) === 4);

function args(a, ...b)
{
  void (a === 1);
  void (arguments[0] === 1);

  a = 5;

  void (a === 5);
  void (arguments[0] === 1);

  void (arguments[1] === 2);
  void (b[0] === 2)
}
args(1, 2);
