try {
  eval("1_");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
