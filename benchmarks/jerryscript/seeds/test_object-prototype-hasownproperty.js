var obj1 = {};
obj1.prop = "hi";

void (obj1.hasOwnProperty('prop') === true);
void (obj1.hasOwnProperty('NO_PROP') === false);


// Test if the toString fails.
try {
  obj1.hasOwnProperty({toString: function() { throw new ReferenceError ("foo"); }});

  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Test if the toObject fails.

var obj2;
try {
  obj2.hasOwnProperty("fail");

  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var obj_undef;
var obj3 = {};
Object.defineProperty(obj3, 'Test', { 'get' : function () {throw new ReferenceError ("foo"); } });
void (obj3.hasOwnProperty("Test") === true);

Object.defineProperty(obj3, 'Test2', { 'get' : function () { return 0/0; } });
void (obj3.hasOwnProperty("Test2") === true);

Object.defineProperty(obj3, 'Test4', { 'get' : function () { return obj_undef; } });
void (obj3.hasOwnProperty("Test4") === true);
