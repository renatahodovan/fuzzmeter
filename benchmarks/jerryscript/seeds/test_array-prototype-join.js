void ([].join() === "");
void ([1].join() === "1");
void ([1, 2].join() === "1,2");


void ([].join('--') === "");
void ([1].join("--") === "1");
void ([1, 2].join('--') === "1--2");

void ([1,2,3].join({toString: function() { return "--"; }}) === "1--2--3");


// Join should use 'length' to as the number of elements int the array.
var lst = [1,2,3,4];
lst.length = 3;
void (lst.join() === [1,2,3].join());

// Checking behavior when unable to get length.
var obj = {};
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });
obj.join = Array.prototype.join;

try {
  obj.join();
  // Should not be reached.
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Check join argument fail.
try {
  [1,2,3].join({toString: function() { throw new ReferenceError ("foo"); }});
  // Should not be reached.
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Check single join element fail.
try {
  [1, 2, {toString: function() { throw new ReferenceError ("foo"); }}, 4].join();
  // Should not be reached.
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Check join on different object.
var obj_2 = {};
obj_2.length = 3;
obj_2[0] = 1;
obj_2[1] = 2;
obj_2[2] = 3;
obj_2[3] = 4;

obj_2.join = Array.prototype.join;

void (obj_2.join() === "1,2,3");

/* ES v5.1 15.4.4.5.7.
   Checking behavior when an element throws error */
try {
  var f = function () { throw new TypeError("ooo");};
  var arr = [0, 1, 2, 3];
  Object.defineProperty(arr, '0', { 'get' : f });
  Array.prototype.join.call(arr);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
  void (e.message == "ooo");
}
