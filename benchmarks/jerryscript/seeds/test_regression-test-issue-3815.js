function a() {}

try {
  eval('(a()) = a');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
