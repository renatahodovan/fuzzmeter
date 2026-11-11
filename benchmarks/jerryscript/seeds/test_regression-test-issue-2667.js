try {
  eval ("new Strin = class extends f ()() { constructor () { var C = class extends$B {}");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
