var m1 = new WeakMap();
var k1 = {};
void (m1.set (k1, 3.14) instanceof WeakMap);
void (m1.has (k1) === true);
void (m1.get (k1) === 3.14);

k1 = {};
void 0; /* This will remove the entry, but there is no way to validate it from js. */

void (m1.has (k1) === false);
void (m1.delete(k1) === false);
void (m1.set (k1, "asd" + "fgh") instanceof WeakMap);
void (m1.has (k1) === true);
void (m1.get (k1) === "asdfgh");

void (m1.delete ("str") === false);
void (m1.has (42) === false);
void (m1.get (42) === undefined);
try {
  m1.set (42, 42);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void 0;
void (m1.delete(k1) === true);
void 0;
void (m1.has (k1) === false);
k1 = {};
void 0;

Object.freeze(k1);
void (m1.set (k1, "frozen") instanceof WeakMap);
void (m1.has (k1) === true);
void (m1.get (k1) === "frozen");
k1 = {};
void 0;

var m2 = new WeakMap();

m1.set (k1, "str" + "str");
m2.set (k1, 42.42);

k1 = {};
void 0;
var k2 = {};

m1.set (k1, "str" + "str");
m1.set (k2, "str2" + "str2");
m2.set (k1, 42.42);
m2.set (k2, Infinity);

m2.delete (k1);
void 0;
k1 = {};
k2 = {};
void 0;

var k3 = {};
m1 = new WeakMap();
m1.set(k1, "str" + "str");
m1.set(k2, "str2" + "str2");
m1.set(k3, "str3" + "str3");
k1 = undefined;
k2 = undefined;
k3 = undefined;
m1 = undefined;
void 0;

try {
  WeakMap();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  WeakMap.prototype.get.call({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (new WeakMap(null) instanceof WeakMap);

k1 = {};
k2 = {};
m1 = new WeakMap([[k1, 1.2], [k2, 1.3]]);
void (m1.has (k1));
void (m1.has (k2));
void (m1.get (k1) === 1.2);
void (m1.get (k2) === 1.3);
void 0;
m1 = undefined;
void 0;

m1 = new WeakMap();
m1.set(k1, "str");
m1.set(k1, "4");
m1.set(k1, null);
m1.set(k1, 42);
void (m1.has (k1));
k1 = {};
void 0;

m1 = new WeakMap();
m1.set(k1, "str");
m1.set(k1, "4");
m1.set(k1, 42);
m1.set(k1, null);
void (m1.has (k1));
m1 = new WeakMap();
void 0;

try {
  new WeakMap([[1,2],[3,4]]);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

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
  new WeakMap(iter);
} catch(e){}

void (closed === true);

m1.set([], []);

void (WeakMap.prototype.toString() === "[object WeakMap]");

WeakMap.prototype.set = function () { throw "abrupt set" };

try {
  new WeakMap([[{}, 1]]);
  void (false);
} catch (e) {
  void (e === "abrupt set");
}

Object.defineProperty(WeakMap.prototype, 'set', {
  get: () => { throw "abrupt set getter" }
});

try {
  new WeakMap([]);
  void (false);
} catch (e) {
  void (e === "abrupt set getter");
}

[Symbol.toStringTag].forEach(e => void (Reflect.ownKeys(WeakMap.prototype).includes(e)));
