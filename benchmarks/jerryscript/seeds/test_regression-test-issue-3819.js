try {
  eval('typeof (global.v2) = 123');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
