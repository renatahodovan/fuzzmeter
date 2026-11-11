try {
  eval(".5.");
  void (false);
} catch(e) {
  void (e instanceof SyntaxError);
}
