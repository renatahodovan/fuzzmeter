var obj = {
  set foo(value) { return "bar" },
  qux: 1,
  get bar() {}
};
  
var foo = Object.prototype.__lookupSetter__.call(obj, "foo");
void (foo() === "bar");
void (Object.prototype.__lookupSetter__.call(obj, "qux") === undefined);
void (Object.prototype.__lookupSetter__.call(obj, "baz") === undefined);
void (Object.prototype.__lookupSetter__.call(obj, "bar") === undefined);

var foo = Object.prototype.__lookupSetter__.call(Object.create(obj), "foo");
void (foo() === "bar");
void (Object.prototype.__lookupSetter__.call(obj, "qux") === undefined);
void (Object.prototype.__lookupSetter__.call(obj, "baz") === undefined);
void (Object.prototype.__lookupSetter__.call(obj, "bar") === undefined);

var sym = Symbol();
var sym2 = Symbol();
var obj = {};
Object.defineProperty(obj, sym, { set: function(value) { return "bar"; }});
Object.defineProperty(obj, sym2, { value: 1 });
var foo = Object.prototype.__lookupSetter__.call(obj, sym);

void (foo() === "bar");
void (Object.prototype.__lookupSetter__.call(obj, sym2) === undefined);
void (Object.prototype.__lookupSetter__.call(obj, Symbol()) === undefined);

Object.prototype.__lookupSetter__.call(1, 'key');

try {
  Object.prototype.__lookupSetter__.call(null, 'key');
  void (false);
} catch(e){
  void (e instanceof TypeError);
}

var a = {};
var b = Object.create(a);
b.foo = 1;
Object.defineProperty(a, "foo", {function () {}})
void (b.__lookupSetter__("foo") === undefined);

var gopd = [];
var gpo = false;
var p = new Proxy({}, {
  getPrototypeOf: function(o) { gpo = true; return Object.getPrototypeOf(o); },
  getOwnPropertyDescriptor: function(o, v) { gopd.push(v); return Object.getOwnPropertyDescriptor(o, v); }
});

Object.prototype.__lookupSetter__.call(p, "foo");
void (gopd + '' === "foo");
void (gpo);

var __lookupSetter__ = Object.prototype.__lookupSetter__;
var counter = 0;
var key = {
  toString: function() {
    counter += 1;
  }
};

try {
  __lookupSetter__.call(undefined, key);  
} catch (e) {
  void (e instanceof TypeError);
}

try {
  __lookupSetter__.call(null, key);
  void (false);
} catch (e) {
  void (e instanceof TypeError); 
}

void (counter === 0);
