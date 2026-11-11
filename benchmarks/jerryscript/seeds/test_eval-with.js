function f() {
  try {
    a;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }

  var o = { a:1 };

  with (o)
  {
    eval("var a = 2")
  }

  void (o.a === 2);
  void (a === undefined);
}
f();

function g() {
  try {
    a;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }

  var o = { a:1 };

  with (o)
  {
    eval("function a() { return 8; }")
  }

  void (o.a === 1);
  void (a() === 8);
}
g();
