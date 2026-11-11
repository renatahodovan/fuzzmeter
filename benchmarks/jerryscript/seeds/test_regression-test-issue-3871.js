try {
  new RegExp('"\\u', 'u');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
