var m = new Map();
void (m.size == 0);
void (m.set(1, 1) === m);
void (m.has(1));
void (m.size == 1);

void (m.set(undefined, 123) === m);
void (m.size == 2);
void (m.has(undefined));
void (m.get(undefined) === 123);

void (m.set(null, 456) === m);
void (m.size == 3);
void (m.has(null));
void (m.get(null) === 456);

void (m.set("strItem", { x:789 }) === m);
void (m.size == 4);
void (m.has("str" + "Item"));
void (m.get("st" + "rItem").x === 789);

void (m.set(12.25, 12.25) === m);
void (m.size == 5);
void (m.has(12 + (function() { return 0.25 })()));
void (m.get(13 - (function() { return 0.75 })()) === 12.25);

void (m.delete(1))
void (m.size == 4);
void (!m.has(1));
void (m.get(1) === undefined);

void (!m.delete(2));

void (m.delete(12 + (function() { return 0.25 })()));
void (m.size == 3);
void (!m.has(12.25));
void (m.get(12.25) === undefined);

void (m.delete("strI" + "tem"))
void (m.delete(undefined))
void (m.size == 1);

void (m.delete(null))
void (m.size == 0);

m.set(1,1)
m.set(2,2)
m.set(3,3)
m.set(1,7)
m.set(1,8)
m.set(2,7)
m.set(2,8)
m.set(3,7)
m.set(3,8)

void (m.size == 3);
void (m.get(1) === 8);
void (m.get(2) === 8);
void (m.get(3) === 8);

m.set(NaN, "not a number");
void (m.size === 4);
void (m.get(NaN) === "not a number");
void (m.get(Number("foo")) === "not a number")

m.set(0, "PosZero");
void (m.size === 5);
m.set(-0, "NegZero");
void (m.size === 5);
void (m.get (0) === "NegZero");
void (m.get (-0) === "NegZero");

var symbolFoo = Symbol ("foo");
m.set (symbolFoo, "SymbolFoo");
void (m.size === 6);
void (m.get(symbolFoo) === "SymbolFoo");

var object = {};
m.set (object, "object");
void (m.size === 7);
void (m.get(object) === "object");
void (m.get({}) === undefined);

var myObj = { o : 4 };
m.set("foo", myObj);
void (m.size === 8);
void (m.get ("foo") === myObj);
void (m.get ("foo").o === 4);

m.clear();
void (m.size === 0);

m.set("foo", myObj);
void (m.size === 1);
void (m.get ("foo") === myObj);
void (m.get ("foo").o === 4);

var mapNameDesc = Object.getOwnPropertyDescriptor (Map, 'name');
void (mapNameDesc.value === "Map");
void (mapNameDesc.writable === false);
void (mapNameDesc.enumerable === false);
void (mapNameDesc.configurable === true);

void (Map.prototype.name === undefined);

m = new Map([{0: "foo", 1: 3}, {0 : "bar", 1 : 2}]);

void (m.size === 2);
void (m.get("foo") === 3);
void (m.get("bar") === 2);

function createIterable(arr, methods = {}) {
  let iterable = function *() {
    let idx = 0;
    while (idx < arr.length) {
      yield arr[idx];
      idx++;
    }
  }();
  iterable['return'] = methods['return'];
  iterable['throw'] = methods['throw'];

  return iterable;
};

var closed = false;
var iter = createIterable([1, 2, 3], {
  'return': function(){ closed = true; return {}; }
});
try {
  new Map(iter);
} catch(e){}

void (closed === true);

var map = new Map();
map.set(-0, "foo");
var k;
map.forEach(function (value, key) {
  k = 1 / key;
});

void (k === Infinity);
void (map.get(+0) === "foo");

[Symbol.iterator, Symbol.toStringTag].forEach(e => void (Reflect.ownKeys(Map.prototype).includes(e)));
