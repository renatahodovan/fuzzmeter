try {
  Symbol.prototype.toString.call ('NonSymbolValue');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Symbol.prototype.toString.call ({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var foo = Symbol ('foo');
void (foo.toString () === "Symbol(foo)");
void (String (foo) === "Symbol(foo)");

var fooObj = Object (foo);
void (fooObj.toString () === "Symbol(foo)");

try {
  String (fooObj);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
