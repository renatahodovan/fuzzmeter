try {
  eval("/*var " + String.fromCharCode(0) + "xx = 1*/");
}
catch (e) {
  void (false);
}

void ("x\0y" !== "x\0z");
