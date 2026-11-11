try {
  (new RegExp("[\\u0020")).exec("u");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  (new RegExp("[\\x20")).exec("x");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
