f();
let g;
function f() {
  void (eval('function g() { return 5}; g')() === 5);
}
