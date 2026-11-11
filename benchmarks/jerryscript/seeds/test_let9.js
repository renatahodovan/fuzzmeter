function f() {
  try {
    a;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }

  eval ("void (a === undefined); { function a() { return 5; } }");
  void (a() === 5);

  /* Variables created by eval can be deleted. */
  delete a;

  try {
    a;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }
}
f();

function g() {
  let a = 1;

  eval ("void (a === 1);"
        + "{ function a() { return 2; } void (a() === 2) }"
        + "void (a === 1);");

  void (a === 1);
}
g();
