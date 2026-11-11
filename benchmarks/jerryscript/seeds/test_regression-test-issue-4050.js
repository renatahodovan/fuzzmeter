try {
  eval(`function write([a] of { }
    (function Test1() {
        write("");
    });`);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
