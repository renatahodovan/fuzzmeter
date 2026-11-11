function f() { return 4 }

exit: {
  void (f() === 6);
  break exit;
  function f() { return 6; }
}
void (f() === 4);

{
  void (f() === 6);
  f = 1;
  void (f === 1);
  function f() { return 6; }
  f = 2;
  void (f === 2);
}
void (f === 1);

function g() { return 3 }
exit: {
  void (g() === 5);
  function g() { return 4; }
  break exit;
  function g() { return 5; }
}
void (g() === 5);

function h() {
  try {
    x;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }

  eval("exit: { void(x() === 8); x = 4; break exit; function x() { return 8; } }");
  void (x === undefined);
}
h();
