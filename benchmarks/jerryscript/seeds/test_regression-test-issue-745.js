try {
  eval("7E9.");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

void (7E9.toString() === "7000000000");
