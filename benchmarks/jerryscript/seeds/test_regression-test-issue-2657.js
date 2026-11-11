try {
  eval ("var Mixin1 = (superclass) => class extends super.lass {};");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
