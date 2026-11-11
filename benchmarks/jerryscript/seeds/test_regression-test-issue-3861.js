try {
  (function() {
    function* generatorFn() {}
    g = generatorFn()
    ownProto = Object.getPrototypeOf(g)
    sharedProto = Object.getPrototypeOf(ownProto)
    propertyIsEnumerable(sharedProto)
  })()
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
