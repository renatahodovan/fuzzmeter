try {
  eval ('function g({["y"]: []}) {}; g({xy: {}})');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  eval ('function g([], {}, [], {}) {}; g()');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
