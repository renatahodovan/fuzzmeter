try {
  eval('P`${*\x10$');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
