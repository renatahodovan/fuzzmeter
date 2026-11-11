var set = new Set();
var int = 1;
void (set.size === 0);
void (set.add (int) === set);
void (set.has (int));
void (set.size === 1);

var str = "foobar"
void (set.add (str) === set);
void (set.has (str));
void (set.size === 2);

var number = 5.78;
void (set.add (number) === set);
void (set.has (number));
void (set.size === 3);

var object = { a : 2, b : 4};
void (set.add (object) === set);
void (set.has (object));
void (set.size === 4);

var func = function () {};
void (set.add (func) === set);
void (set.has (func));
void (set.size === 5);

var symbol = Symbol ("foo");
void (set.add (symbol) === set);
void (set.has (symbol));
void (set.size === 6);

void (!set.has(5));
void (!set.has("foo"));
void (!set.has({ a : 2, b : 4}));
void (!set.has(function () {}));
void (!set.has(Symbol ("foo")));

var elements = [int, str, number, object, func, symbol];

var i = 0;
set.forEach (function (value, key) {
  void (key === elements[i]);
  void (value === elements[i]);
  i++;
});

void (set.delete (int));
void (set.size === 5);
void (set.delete (str));
void (set.size === 4);
void (set.delete (number));
void (set.size === 3);
void (set.delete (object));
void (set.size === 2);
void (set.delete (func));
void (set.size === 1);
void (set.delete (symbol));
void (set.size === 0);

set = new Set([1, 2, 3, 4]);
void (set.has(1));
void (set.has(2));
void (set.has(3));
void (set.has(4));

void (set.size === 4);
void (set.add (2) === set);
void (set.size === 4);
void (set.delete (2));
void (set.size === 3);

set.clear();
void (set.size === 0);

set.add(3);
void (set.delete(3));
void (!set.delete(3));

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
var add = Set.prototype.add;
Set.prototype.add = function(){ throw 0 };
try {
  new Set(iter);
} catch(e){}
Set.prototype.add = add;

void (closed === true);

/* Test third argument of callback */
var s = new Set([1, 2, 3]);

s.forEach(function(value, key, thisArg) {
  void (typeof thisArg === "object");
  void (thisArg === s);
});

var set = new Set();
set.add(-0);
var k;
set.forEach(function (value) {
  k = 1 / value;
});

void (k === Infinity);
void (set.has(+0) === true);

[Symbol.iterator, Symbol.toStringTag].forEach(e => void (Reflect.ownKeys(Set.prototype).includes(e)));
