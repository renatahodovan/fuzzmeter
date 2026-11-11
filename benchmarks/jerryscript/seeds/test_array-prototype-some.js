var array = ["foo", [], Infinity, 4];

function f(arg1, arg2, arg3) {
  void (arg1 === array[arg2]);
  void (arg3 === array);
  return false;
}

void (array.some(f) === false);

function g(arg1, arg2, arg3) {
  if (arg1 === 1) {
    return true;
  } else {
    return false;
  }
}

var arr1 = [2, 2, 2, 2, 2, 2];
void (arr1.some(g) === false);

var arr2 = [2, 2, 2, 2, 2, 1];
void (arr2.some(g) === true);

// Checking behavior when unable to get length
var obj = { some : Array.prototype.some };
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.some(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = { some : Array.prototype.some, length : 1};
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.some(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
