try {
  "[]{83}".match("(?=){12,8}");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
