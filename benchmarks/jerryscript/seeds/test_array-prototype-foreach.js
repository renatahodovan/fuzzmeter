var array = ["foo", [], Infinity, 4]

function f(arg1, arg2, arg3) {
  void (arg1 === array[arg2]);
  void (arg3 === array);
}

array.forEach(f);

// Checking behavior when unable to get length
var obj = {};
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });
obj.forEach = Array.prototype.forEach;

try {
  obj.forEach(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = {}
obj.length = 1;
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });
obj.forEach = Array.prototype.forEach

try {
  obj.forEach(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
