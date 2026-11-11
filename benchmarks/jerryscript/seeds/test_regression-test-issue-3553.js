var src = "0?0:0+++++0";

try {
  eval (src);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
