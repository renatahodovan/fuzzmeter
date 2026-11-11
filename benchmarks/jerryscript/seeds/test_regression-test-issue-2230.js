try {
  ((new RegExp("[\\u0")).exec("u"));
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  ((new RegExp("[\\x0")).exec("x"));
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
