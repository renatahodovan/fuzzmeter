var array = []

void (array.length === 0);

array.unshift("foo");
void (array.length === 1);
void (array[0] === "foo");

array.unshift(new Array())
void (array.length === 2);
void (array[0] instanceof Array);
void (array[1] === "foo")

array.unshift(Infinity);
void (array.length === 3);
void (array[0] === Infinity);
void (array[1] instanceof Array);
void (array[2] === "foo")

array.unshift("bar", 0);
void (array.length === 5);
void (array[0] === "bar");
void (array[1] === 0);
void (array[2] === Infinity);
void (array[3] instanceof Array);
void (array[4] === "foo")


// Checking behavior when no length property defined
var obj = { unshift : Array.prototype.unshift };

void (obj.length === undefined);
obj.unshift(1,2,3);
void (obj.length === 3);

// Checking behavior when unable to get length
var obj = { unshift : Array.prototype.unshift };
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.unshift(1);
  void (false)
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to set length
var obj = { unshift : Array.prototype.unshift };
Object.defineProperty(obj, 'length', { 'set' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.unshift(2);
  void (false)
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable shift elements
var obj = { unshift : Array.prototype.unshift, length : 1 };
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.unshift(3);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

var obj = { unshift : Array.prototype.unshift, length : 1 };
Object.defineProperty(obj, '0', { 'set' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.unshift(4);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when a property is not defined
var obj = { '0' : "foo", '2' : "bar", length : 3, unshift : Array.prototype.unshift };
void (obj.unshift("baz") === 4);
void (obj[0] === "baz");
void (obj[1] === "foo");
void (obj[2] === undefined);
void (obj[3] === "bar");

/* ES v5.1 15.4.4.13.6.d.ii.
   Checking behavior when the array is freezed */
try {
  var arr = [0, 1];
  Object.freeze(arr);
  Array.prototype.unshift.call(arr, 2, 3);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.13.6.e.i.
   Checking behavior when the array has only one property and bigger length */
try {
  var arr = { length : 9 };
  Object.defineProperty(arr, '6', { value : 2 });
  Array.prototype.unshift.call(arr, 2, 3);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var arrayLike = {get 5() { throw "shouldn't throw"; }};
arrayLike.length = 10;
Array.prototype.unshift.call(arrayLike);
