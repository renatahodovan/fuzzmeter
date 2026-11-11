var array = ["foo", [], Infinity, 4]

void (array.length === 4);

void (array.shift() === "foo");
void (array.length === 3);

var a = array.shift();
void (a instanceof Array);
void (array.length === 2);

void (array.shift() === Infinity);
void (array.length === 1);

void (array.shift() === 4);
void (array.length === 0);

void (array.shift() === undefined);
void (array.length === 0);

var referenceErrorThrower = function () {
  throw new ReferenceError ("foo");
}

// Checking behavior when unable to get length
var obj = { shift : Array.prototype.shift };
Object.defineProperty(obj, 'length', { 'get' : referenceErrorThrower });

try {
  obj.shift();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to set length
var obj = { shift : Array.prototype.shift };
Object.defineProperty(obj, 'length', { 'set' : referenceErrorThrower });

try {
  obj.shift();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when no length property defined
var obj = { shift : Array.prototype.shift };
void (obj.length === undefined)
void (obj.shift() === undefined)
void (obj.length === 0)

// Checking behavior when unable to get element
var obj = { shift : Array.prototype.shift, length : 1 };
Object.defineProperty(obj, '0', { 'get' : referenceErrorThrower });

try {
  obj.shift();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

/* ES v5.1 15.4.4.9.7.c.
   Checking behavior when the array is freezed */
try {
  f = function () { throw new ReferenceError("getter"); };
  arr =  { length : 9 };
  Object.defineProperty(arr, '8', { 'get' : f });
  Array.prototype.shift.call(arr);
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
  void (e.message == "getter");
}

/* ES v5.1 15.4.4.9.7.d.ii.
   Checking behavior when the array is freezed */
try {
  arr =  { length : 9 };
  Object.defineProperty(arr, '8', { value : 8 });
  Object.defineProperty(arr, '7', { value : 7 });
  Array.prototype.shift.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.9.7.e.i.
   Checking behavior when the first element is null */
try {
  arr = { length : 9 };
  Object.defineProperty(arr, '0', { value : null });
  Array.prototype.shift.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.9.8.
   Checking behavior when last element is not writable */
try {
  arr = { length : 9 };
  Object.defineProperty(arr, '8', { writable : false });
  Array.prototype.shift.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.9.9.
   Checking behavior when the array is freezed */
try {
  arr = { length : 9 };
  Object.freeze(arr);
  Array.prototype.shift.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
