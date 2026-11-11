try {
  // By default bound functions always support new operator.
  // However, arrow functions must throw an error even in this case.

  var f = (() => 1).bind();

  new f;

  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
