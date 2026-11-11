try {
  new RegExp("\{{91[06,456}");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
