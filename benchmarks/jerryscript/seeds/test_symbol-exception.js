try {
  undefined[Symbol ("foo")];
  void (false);
} catch (e) {
  /* Error message: Cannot read property 'Symbol(foo)' of undefined */
  void (e instanceof TypeError);
}
