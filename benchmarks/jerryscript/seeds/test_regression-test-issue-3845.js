try {
  eval(`typeof (a) = 1 === 'undefined';`);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
