var object = {};
var symbol = Symbol("symbol");

Object.defineProperties(object, {
  a: {
    value: 42,
    enumerable: true
  },
  b: {
    value: "foo",
    enumerable: false
  },
  [symbol]: {
    value: "symbol",
    enumerable: true
  }
});

// Object.keys and Object.entries should have the same keys
var keys = Object.keys(object);
var entries = Object.entries(object);

void (keys.length === entries.length);
for (let i = 0; i < keys.length; i++) {
  void (keys[i] === entries[i][0]);
}

// Test object entries
var entries = Object.entries(object);
void (entries instanceof Array);
void (entries.length === 1);
void (entries[0].length === 2);
void (entries[0][0] === "a");
void (entries[0][1] === 42);

// Test array entries
var array = [1, 2, "three"];
var entries = Object.entries(array);

void (entries instanceof Array);
void (entries.length === array.length);

for (let i = 0; i < entries.length; i++) {
  void (entries[i][0] === i + "");
  void (entries[i][1] === array[i]);
}

// Test prototype chain
function Parent() {}
Parent.prototype.inheritedMethod = function() {};

function method() {};
function Child() {
  this.prop = 5;
  this.method = method;
}

Child.prototype = new Parent;
Child.prototype.prototypeMethod = function() {};

var entries = Object.entries (new Child());
void (entries.length === 2);
void (entries[0][0] === "prop");
void (entries[0][1] === 5);
void (entries[1][0] === "method");
void (entries[1][1] === method);

// Test with primitive values
var entries = Object.entries(true);
void (entries instanceof Array);
void (entries.length === 0);

try {
  Object.entries(undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

try {
  Object.entries(null);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

// Test proxy object
var object = {};

Object.defineProperties(object, {
  a: {
    value: "foo",
    enumerable: false
  },
  b: {
    value: "bar",
    enumerable: true,
    writable: false
  }
});

var proxy = new Proxy(object, {
  getOwnPropertyDescriptor: function(o, v) {
    handlers.push("D");
    return Object.getOwnPropertyDescriptor(o, v);
  },
  get: function(o, v) {
    handlers.push("G");
    return o[v];
  }
});

var handlers = [];
var entries = Object.entries(proxy);

void (entries.length === 1);
void (entries[0][0] === "b");
void (entries[0][1] === "bar");
void (handlers.length === 3);
void (handlers.toString() === "D,D,G");

// exception during enumeration
var obj = {
  get a() { throw "error" },
  get b() { throw "shouldn't run" }
};

try {
  Object.entries(obj);
} catch (err) {
  void (err == "error")
}
