try {
  eval('0x1_');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
