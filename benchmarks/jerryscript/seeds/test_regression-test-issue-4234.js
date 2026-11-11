try {
  1 < Symbol(1)
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Symbol(1) < 1
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  1n < Symbol(1)
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Symbol(1) < 1n
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
