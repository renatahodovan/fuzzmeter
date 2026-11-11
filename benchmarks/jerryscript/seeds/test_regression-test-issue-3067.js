// Test case minimalized from issue #3067

function f () { }

class B extends f {
  constructor () {
    super (0)
    super.$
    this.$ = $
  }
}

try {
  var b = new B;
  void (false);
} catch (ex) {
  void (ex instanceof ReferenceError);
}
