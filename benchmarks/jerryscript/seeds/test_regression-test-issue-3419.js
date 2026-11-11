try {
  eval ('Function("[]", 0)()');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
