try {
  eval(`var a = {"foo//b", };`);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
