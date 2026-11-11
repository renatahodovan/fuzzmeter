// Test array
var arr = ['a', 'b', 'c'];
var props = Object.keys(arr);
// props should contain: 0,1,2 and the order is not defined!
void (props.indexOf("0") !== -1);
void (props.indexOf("1") !== -1);
void (props.indexOf("2") !== -1);
void (props.length === 3);

// Test object
var obj = {key1: 'a', key3: 'b', key2: 'c', key4: 'c', key5: ''};
props = Object.keys(obj);
// props should contain: key1,key2,key3,key4,key5 and the order is not defined!
void (props.indexOf("key1") !== -1);
void (props.indexOf("key2") !== -1);
void (props.indexOf("key3") !== -1);
void (props.indexOf("key4") !== -1);
void (props.indexOf("key5") !== -1);
void (props.length === 5);

var obj2 = {};
Object.defineProperties(obj2, {
    key_one: {enumerable: true, value: 'one'},
    key_two: {enumerable: false, value: 'two'},
});

props = Object.keys(obj2);
// props should contain: key_one
void (props.indexOf("key_one") !== -1);
void (props.indexOf("key_two") === -1);
void (props.length === 1);

// Test prototype chain
function Parent() {}
Parent.prototype.inheritedMethod = function() {};

function Child() {
  this.prop = 5;
  this.method = function() {};
}
Child.prototype = new Parent;
Child.prototype.prototypeMethod = function() {};

props = Object.keys (new Child());
// props should contain: prop,method and the order is not defined!
void (props.indexOf("prop") !== -1);
void (props.indexOf("method") !== -1);
void (props.length === 2);

var o = {};

Object.defineProperty(o, 'a', {
  value: "OK",
  writable: true,
  enumerable: true,
  configurable: true
});

Object.defineProperty(o, 'b', {
  value: "NOT_OK",
  writable: true,
  enumerable: false,
  configurable: true
});

Object.defineProperty(o, 'c', {
  value: "OK",
  writable: true,
  enumerable: true,
  configurable: true
});

props = Object.keys(o);
void (props.length === 2);
void (o[props[0]] === "OK");
void (o[props[1]] === "OK");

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
var keys = Object.keys(proxy);

void (keys.length === 1);
void (keys[0] === "b");
void (handlers.length === 2);
void (handlers.toString() === "D,D");
