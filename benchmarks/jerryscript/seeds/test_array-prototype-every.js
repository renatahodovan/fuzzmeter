var array = ["foo", [], Infinity, 4];

function f(arg1, arg2, arg3) {
  void (arg1 === array[arg2]);
  void (arg3 === array);
  return true;
}

void (array.every(f) === true);

function g(arg1, arg2, arg3) {
  if (arg1 === 1) {
    return true;
  } else {
    return false;
  }
}

var arr1 = [1, 1, 1, 1, 1, 2];
void (arr1.every(g) === false);

var arr2 = [1, 1, 1, 1, 1, 1];
void (arr2.every(g) === true);

// Checking behavior when unable to get length
var obj = { every : Array.prototype.every };
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.every(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = { every : Array.prototype.every, length : 1};
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.every(f);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
