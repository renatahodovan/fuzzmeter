var a = 1;
var b = 2;

function f(x = eval("eval('var a = 3; function b() { return 4 } () => a')"), y = b) {
  eval("eval('var a = 5; function b() { return 6 }')");

  void (a === 5);
  void (b() === 6);

  void (x() === 3);
  void (y() === 4);

  delete a;
  delete b;

  void (a === 3);
  void (b() === 4);

  void (x() === 3);
  void (y() === 4);

  delete a;
  delete b;

  void (a === 1);
  void (b === 2);

  void (x() === 1);
  void (y() === 4);
}
f()

function g() {
  'use strict'

  function h(x, y = function() { return x }) {
    var x = 2;

    /* This should not overwrite y. */
    eval("var y = 3; void (y === 3)");

    void (x === 2);
    void (typeof y === "function");
    void (y() === 1);
  }
  h(1);
}
g();

function h(a, get = () => a, set = (v) => a = v) {
  void (a === 1);

  var a = 2;

  void (a === 2);
  void (get() === 1);

  set(3)
  a = 4;

  void (a === 4);
  void (get() === 3);
}
h(1);

function i([a], get = () => a, set = (v) => a = v) {
  void (a === 1);

  var a;
  void (a === 1);

  a = 2;

  void (a === 2);
  void (get() === 1);

  set(3)
  a = 4;

  void (a === 4);
  void (get() === 3);
}
i([1]);

function j(a = eval()) {
  var a = 3.14;

  try {
    eval("throw 1; function a() { return 8; }")
    void (false)
  } catch (e) {
    void (e === 1)
  }

  void (a() === 8)
}
j()
