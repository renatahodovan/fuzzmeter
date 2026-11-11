{
  try {
    f()
    void (false)
  } catch (e) {
    void (e instanceof ReferenceError)
  }

  let a = 1;

  try {
    f()
    void (false)
  } catch (e) {
    void (e instanceof ReferenceError)
  }

  let [b] = [2];

  try {
    f()
    void (false)
  } catch (e) {
    void (e instanceof ReferenceError)
  }

  const {c} = { c:3 };

  f();
  function f() { void (a + b + c === 6) }
}

{
  let a = 3;
  let [b] = [4];
  const {c} = { c:5 };

  let f = (function () { void (a + b + c === 12) })
  f();

  {
    function g() { void (a + b + c === 12) }
    g();
  }
}

{
  class C {}

  void (function () { return C } () === C);
}
