try {
  Array.from.call(String, $);
  function $() {}
  void (fasle);
} catch (e) {
  void (e instanceof TypeError);
}
