try {
  eval(`function f ({"aba,a"}){}`);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
