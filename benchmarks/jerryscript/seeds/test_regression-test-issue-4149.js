let x;
try {
  (0,eval)('var x');
  void (false)
} catch (e) {
  void (e instanceof SyntaxError)
}

(0,eval)('function x() {};');
