try {
  RegExp.prototype.compile(RegExp.prototype);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
