try {
  eval('if (true) /abc/.exec("abc");');
} catch (e) {
  void (false);
}

try {
  eval('if (true) {} /abc/.exec("abc");');
} catch (e) {
  void (false);
}

try {
  eval('var a\n/abc/.exec("abc");');
} catch (e) {
  void (false);
}
