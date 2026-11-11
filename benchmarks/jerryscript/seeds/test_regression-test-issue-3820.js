try {
  eval('(isNaN(parseFloat("."))) = \'abcd\'');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
