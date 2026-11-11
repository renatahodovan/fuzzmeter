try {
  eval("var obj = { m() {super.8 = 17;} };");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
