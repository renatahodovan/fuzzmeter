try {
  var A = class extends null { }
  new A;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
