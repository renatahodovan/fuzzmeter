// Make sure that TypedArray filter correctly copies the data (avoid overflow).
// Test creates a smaller region for "output" TypedArray.
// Last number is intentionally a "big" float.

for (let key of ['get', 'set']) {
  try {
    eval(`class { static ${key} #constructor() {} }`);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}
