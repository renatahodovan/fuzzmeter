var o = {};
o.__defineSetter__('foo', function(val) { this.bar = val; });
o.foo = 5;
void (o.foo === undefined); // undefined
void (o.bar === 5); 

var obj = {};
function bar() {}
Object.prototype.__defineSetter__.call(obj, "foo", bar);
var prop = Object.getOwnPropertyDescriptor(obj, "foo");
void (prop.set === bar);
void (!prop.writable);
void (prop.configurable);
void (prop.enumerable);

var obj = {};
var sym = Symbol();
function bar(baz) {}
Object.prototype.__defineSetter__.call(obj, sym, bar);
var prop = Object.getOwnPropertyDescriptor(obj, sym);
void (prop.set === bar);
void (!prop.writable);
void (prop.configurable);
void (prop.enumerable);

var key = '__accessors_test__';
Object.prototype.__defineSetter__.call(1, key, function(){});

try {
  Object.prototype.__defineSetter__.call(null, key, function(){});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var def = [];
var p = new Proxy({}, { defineProperty: function(o, v, desc) { def.push(v); Object.defineProperty(o, v, desc); return true; }});
Object.prototype.__defineSetter__.call(p, "foo", Object);
void (def + '' === "foo");

var func = function() {};
var subject = Object.defineProperty(
  {}, 'attr', { value: 1, configurable: false }
);

try {
  subject.__defineSetter__('attr', func);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var subject = Object.preventExtensions({ existing: null });

subject.__defineSetter__('existing', func);

try {
  subject.__defineSetter__('brand new', func);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var __defineSetter__ = Object.prototype.__defineSetter__;
var counter = 0;
var key = {
  toString: function() {
    counter += 1;
  }
};

try {
  __defineSetter__.call(undefined, key, func);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  __defineSetter__.call(null, key, func);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (counter === 0);

var subject = {};
var symbol = Symbol('');
var counter = 0;
var key = {
  toString: function() {
    counter += 1;
  }
};

try {
  subject.__defineSetter__(key, '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  subject.__defineSetter__(key, 23);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  subject.__defineSetter__(key, true);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  subject.__defineSetter__(key, symbol);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  subject.__defineSetter__(key, {});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (counter === 0);
