function* g(a) {
    yield* a;
    return -3.14;
}

try {
  var iter = g("foo" + "bar");
  new WeakMap(iter);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
