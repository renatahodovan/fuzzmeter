function f(a) {
  function a() {
    return 5;
  }

  void (typeof a === "function");
  void (a () === 5);
  void (arguments[0] () === 5);
}

f (6);
