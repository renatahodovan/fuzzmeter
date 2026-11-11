var array = [4, 3, 2, 1, 0]

array.reverse();

for (i = 0; i < array.length; i++) {
  void (array[i] === i);
}

// Checking behavior when unable to get length
var obj = { reverse : Array.prototype.reverse };
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.reverse();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = { reverse : Array.prototype.reverse, length : 3 };
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.reverse();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

/* ES v5.1 15.4.4.8.6.e.
   Checking behavior when unable to get the last element */
var obj = { reverse : Array.prototype.reverse, length : 4 };
Object.defineProperty(obj, '3', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.reverse();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

/* ES v5.1 15.4.4.8.6.h.i.
   Checking behavior when first 3 elements are not writable */
try {
  var arr = [,,, 3, 4, 5, 6,,,,,,,,,0, 1, 2, 3, 4, 5, 6];
  Object.defineProperty(arr, '0', {});
  Object.defineProperty(arr, '1', {});
  Object.defineProperty(arr, '2', {});
  Array.prototype.reverse.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.8.6.h.ii.
   Checking behavior when last 3 elements are not writable */
try {
  var arr = [0, 1, 2, 3, 4, 5, 6,,,,,,,,,0, 1, 2, 3,,,];
  Object.defineProperty(arr, '19', {});
  Object.defineProperty(arr, '20', {});
  Object.defineProperty(arr, '21', {});
  Array.prototype.reverse.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.8.6.i.i.
   Checking behavior when first elements do not exist and the array is freezed */
try {
  var arr = [,,,,,,,,,,,,,,,,0, 1, 2, 3, 4, 5, 6];
  arr = Object.freeze(arr);
  Array.prototype.reverse.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.8.6.i.ii.
   Checking behavior when unable to get the first 2 elements */
var obj = { reverse : Array.prototype.reverse, length : 4 };
Object.defineProperty(obj, '2', { value : 0 });
Object.defineProperty(obj, '3', { value : 0 });
try {
  obj.reverse();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.8.6.j.i.
   Checking behavior when unable to get the last 2 elements */
var obj = { reverse : Array.prototype.reverse, length : 4 };
Object.defineProperty(obj, '0', { value : 0 });
Object.defineProperty(obj, '1', { value : 0 });
try {
  obj.reverse();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
