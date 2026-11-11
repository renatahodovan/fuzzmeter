try {
  eval("async(a,b+)")
  void (false)
} catch (e) {
  void (e instanceof SyntaxError)
}
