try {
  var v0 = Object.freeze (RegExp ("foo", "g")).compile ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
