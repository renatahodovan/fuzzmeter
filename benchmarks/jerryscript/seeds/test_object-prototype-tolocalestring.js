var obj1 = {};
obj1.toString = function () { return "mystring"; }

void (obj1.toLocaleString() === "mystring");

var obj2 = {a: 3};
void (obj2.toLocaleString() === "[object Object]");


var obj3 = {toLocaleString: function() { throw ReferenceError ("foo"); }};
try {
  obj3.toLocaleString();

  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Test invalid toString call
var obj4 = {toString: 2};
try {
  obj4.toLocaleString();

  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Test undefined toString call
var obj5 = {};
var obj6;
obj5.toString = obj6
try {
  obj5.toLocaleString();

  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
