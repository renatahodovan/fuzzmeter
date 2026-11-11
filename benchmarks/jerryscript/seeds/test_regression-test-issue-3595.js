// Test if the native function as constructor is correctly invoked
// when used as parent "class"

var src = "({ $($) { a(...args) }";

try {
  eval (src);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
