// Test array
var arr = ["a", "b", "c"];
var values = Object.values(arr);

void (values.indexOf("a") === 0);
void (values.indexOf("b") === 1);
void (values.indexOf("c") === 2);
void (values.length === 3);

// Test object
var obj = {key1: "a", key3: "b", key2: "c", key4: "d", key5: "e"};
var values = Object.values(obj);

void (values.indexOf("a") === 0);
void (values.indexOf("b") === 1);
void (values.indexOf("c") === 2);
void (values.indexOf("d") === 3);
void (values.indexOf("e") === 4);
void (values.length === 5);

var obj2 = {};
Object.defineProperties(obj2, {
    key_one: {enumerable: true, value: "one"},
    key_two: {enumerable: false, value: "two"},
});

var values = Object.values(obj2);
// values should contain: key_one
void (values.indexOf("one") === 0);
void (values.indexOf("two") === -1);
void (values.length === 1);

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

var values = Object.values(new Child());

void (values.indexOf(5) === 0);
void (values.indexOf(method) === 1);
void (values.length === 2);

// Check enumerable properties
var o = {};

Object.defineProperty(o, "a", {
  value: "OK a",
  writable: true,
  enumerable: true,
  configurable: true
});

Object.defineProperty(o, "b", {
  value: "NOT_OK",
  writable: true,
  enumerable: false,
  configurable: true
});

Object.defineProperty(o, "c", {
  value: "OK c",
  writable: true,
  enumerable: true,
  configurable: true
});

var values = Object.values(o);
void (values.length === 2);
void (values[0] === "OK a");
void (values[1] === "OK c");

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
var values = Object.values(proxy);

void (values.length === 1);
void (values[0] === "bar")
void (handlers.length === 3);
void (handlers.toString() === "D,D,G");

// exception during enumeration
var obj = {
  get a() { throw "error" },
  get b() { throw "shouldn't run" }
};

try {
  Object.values(obj);
} catch (err) {
  void (err == "error")
}
