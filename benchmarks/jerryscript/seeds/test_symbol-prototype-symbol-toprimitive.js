try {
  Symbol.prototype[Symbol.toPrimitive].call ('NonSymbolValue');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Symbol.prototype[Symbol.toPrimitive].call ({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var foo = Symbol ('foo');
void (foo[Symbol.toPrimitive] () === foo);

var fooObj = Object (foo);
void (fooObj[Symbol.toPrimitive] () === foo);
