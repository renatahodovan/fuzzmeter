try {
  eval('function a ({ *x:x }) {}')
  void (false)
} catch (e) {
  void (e instanceof SyntaxError)
}
