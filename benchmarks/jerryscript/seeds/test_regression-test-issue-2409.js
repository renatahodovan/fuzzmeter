// Must be a success.
eval('g\\u0065t: break get')

try {
  // Must be a fail.
  eval('({ g\\u0065t a() {} })')
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

// Must be a success.
eval('({ g\\u0065t: 5 })')
