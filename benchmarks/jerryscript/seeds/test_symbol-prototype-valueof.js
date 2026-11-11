try {
  Symbol.prototype.valueOf.call ('NonSymbolValue');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Symbol.prototype.valueOf.call ({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var foo = Symbol ('foo');
void (foo.valueOf () === foo);

var fooObj = Object (foo);
void (fooObj.valueOf () === foo);
