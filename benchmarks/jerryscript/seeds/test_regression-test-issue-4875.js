try {
  Atomics.sub({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
