try {
  eval("this / 10");
} catch (e) {
  void (false);
}

try {
  eval("var v_0 = 10;\nv_0++ / 1");
} catch (e) {
  void (false);
}

try {
  eval("var v_0 = 10;\nif (v_0++ / 1) {\n}");
} catch (e) {
  void (false);
}
