var obj = {
  get foo() { return "bar" },
  qux: 1,
  set bar(value) { this.x = value }
};

var foo = Object.prototype.__lookupGetter__.call(obj, "foo");
void (foo() === "bar");
void (Object.prototype.__lookupGetter__.call(obj, "qux") === undefined);
void (Object.prototype.__lookupGetter__.call(obj, "baz") === undefined);
void (Object.prototype.__lookupGetter__.call(obj, "bar") === undefined);

var foo = Object.prototype.__lookupGetter__.call(Object.create(obj), "foo");
void (foo() === "bar");
void (Object.prototype.__lookupGetter__.call(obj, "qux") === undefined);
void (Object.prototype.__lookupGetter__.call(obj, "baz") === undefined);
void (Object.prototype.__lookupGetter__.call(obj, "bar") === undefined);

var sym = Symbol();
var sym2 = Symbol();
var obj = {};
Object.defineProperty(obj, sym, { get: function() { return "bar"; }});
Object.defineProperty(obj, sym2, { value: 1 });
var foo = Object.prototype.__lookupGetter__.call(obj, sym);

void (foo() === "bar");
void (Object.prototype.__lookupGetter__.call(obj, sym2) === undefined);
void (Object.prototype.__lookupGetter__.call(obj, Symbol()) === undefined);

Object.prototype.__lookupGetter__.call(1, 'key');

try {
  Object.prototype.__lookupGetter__.call(null, 'key');
  void (false);
} catch(e){
  void (e instanceof TypeError);
}

var a = {};
var b = Object.create(a);
b.foo = 1;
Object.defineProperty(a, "foo", {function () {}})
void (b.__lookupGetter__("foo") === undefined);

var gopd = [];
var gpo = false;
var p = new Proxy({}, {
  getPrototypeOf: function(o) { gpo = true; return Object.getPrototypeOf(o); },
  getOwnPropertyDescriptor: function(o, v) { gopd.push(v); return Object.getOwnPropertyDescriptor(o, v); }
});

Object.prototype.__lookupGetter__.call(p, "foo");
void (gopd + '' === "foo");
void (gpo === true);

var __lookupGetter__ = Object.prototype.__lookupGetter__;
var counter = 0;
var key = {
  toString: function() {
    counter += 1;
  }
};

try {
  __lookupGetter__.call(undefined, key);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  __lookupGetter__.call(null, key);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (counter === 0);
