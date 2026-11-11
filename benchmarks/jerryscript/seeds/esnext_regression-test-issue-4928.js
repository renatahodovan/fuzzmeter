try {
  eval('var { a, b, ...rest }"');
  void (false);
} catch(e) {
  void (e instanceof SyntaxError);
}
