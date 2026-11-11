var m1 = new WeakSet();

var k1 = {};
void (m1.add (k1) instanceof WeakSet);
void (m1.has (k1) === true);

k1 = {};
void 0; /* This will remove the entry, but there is no way to validate it from js. */

void (m1.has (k1) === false);
void (m1.delete(k1) === false);
void (m1.add (k1) instanceof WeakSet);
void (m1.has (k1) === true);

void (m1.delete ("str") === false);
void (m1.has (42) === false);

try {
  m1.add (42);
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
void (m1.add (k1) instanceof WeakSet);
void (m1.has (k1) === true);
k1 = {};
void 0;

var m2 = new WeakSet();

k1 = {};
void 0;
var k2 = {};

m1.add (k1);
m1.add (k2);
m2.add (k1);
m2.add (k2);

m2.delete (k1);
void 0;
k1 = {};
k2 = {};
void 0;

new WeakSet().add(new WeakSet().add(new WeakSet().add(new WeakSet().add(new WeakSet().add(new WeakSet().add(new WeakSet()))))));
void 0;

try {
  WeakSet();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  WeakSet.prototype.get.call({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (new WeakSet(null) instanceof WeakSet);

k1 = {};
k2 = {};
m1 = new WeakSet([k1, k2]);
void (m1.has (k1));
void (m1.has (k2));
void 0;
m1 = undefined;
void 0;

m1 = new WeakSet();
k1 = {};
m1.add (k1);
m1.add (k1);
m1.add (k1);
void (m1.has (k1));
k1 = {};
void 0;

m1 = new WeakSet();
m1.add (k1);
m1.add (k1);
m1.add (k1);
void (m1.has (k1));
m1 = new WeakSet();
void 0;

try {
  new WeakSet([1,2,3,4]);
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

m1.add([]);

void (WeakSet.prototype.toString() === "[object WeakSet]");

WeakSet.prototype.add = function () { throw "abrupt add" };

try {
  new WeakSet([{}]);
  void (false);
} catch (e) {
  void (e === "abrupt add");
}

Object.defineProperty(WeakSet.prototype, 'add', {
  get: () => { throw "abrupt add getter" }
});

try {
  new WeakSet([]);
  void (false);
} catch (e) {
  void (e === "abrupt add getter");
}

[Symbol.toStringTag].forEach(e => void (Reflect.ownKeys(WeakSet.prototype).includes(e)));
