try {
  eval("var" + "\u2029" + 'g\\u0065t: break get' );
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
