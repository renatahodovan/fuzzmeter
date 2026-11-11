var symbolFoo = Symbol ('foo');
var symbolBar = Symbol ('bar');

var obj = {
  _a : 5,
  get [symbolFoo]() {
    return this._a;
  },
  set [symbolFoo](a) {
    this._a = a;
  },
  [symbolBar] : 10
}

/* Test accessor properties */
void (obj[symbolFoo] === 5);
obj[symbolFoo] = 6;
void (obj[symbolFoo] === 6);

/* Test nameddata properties */
void (obj[symbolBar] === 10);
obj[symbolBar] = 20;
void (obj[symbolBar] === 20);
