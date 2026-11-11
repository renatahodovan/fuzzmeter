var obj = {};

// Test if the toString fails.
try {
  obj.propertyIsEnumerable({ toString: function() { throw new ReferenceError ("foo"); } });

  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Test if the toObject fails.
var obj1;
try {
  obj1.propertyIsEnumerable("fail");

  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var array = [];
obj.prop = "bar";
array[0] = "bar";

void (obj.propertyIsEnumerable('prop') === true);
void (array.propertyIsEnumerable(0) === true);

void (obj.propertyIsEnumerable('length') === false);
void (array.propertyIsEnumerable('length') === false);
void (Math.propertyIsEnumerable('random') === false);

// Creating a new property
Object.defineProperty(obj, 'prop1', { value: 'foo', enumerable: true });
Object.defineProperty(obj, 'prop2', { value: 'foo', enumerable: false });
Object.defineProperty(obj, 'prop3', { value: 'foo' });
void (obj.propertyIsEnumerable('prop1') === true);
void (obj.propertyIsEnumerable('prop2') === false);
void (obj.propertyIsEnumerable('prop3') === false);

Object.defineProperty(array, 'prop1', { value: 'foo', enumerable: true });
Object.defineProperty(array, 'prop2', { value: 'foo', enumerable: false });
Object.defineProperty(array, 'prop3', { value: 'foo' });
void (array.propertyIsEnumerable('prop1') === true);
void (array.propertyIsEnumerable('prop2') === false);
void (array.propertyIsEnumerable('prop3') === false);

// Modify an existing one
Object.defineProperty(obj, 'prop', { value: 'foo', enumerable: false });
void (obj.propertyIsEnumerable('prop') === false);
Object.defineProperty(obj, 'prop', { value: 'foo', enumerable: true });
void (obj.propertyIsEnumerable('prop') === true);

Object.defineProperty(array, 0, { value: 'foo', enumerable: false });
void (array.propertyIsEnumerable(0) === false);
Object.defineProperty(array, 0, { value: 'foo', enumerable: true });
void (array.propertyIsEnumerable(0) === true);

// Enumerability of inherited properties
function construct1()
{
  this.prop1 = 'foo';
}

function construct2()
{
  this.prop2 = 'foo';
}

construct2.prototype = new construct1;
construct2.prototype.constructor = construct2;

var obj2 = new construct2();
obj2.prop3 = 'foo';

void (obj2.propertyIsEnumerable('prop3') === true);
void (obj2.propertyIsEnumerable('prop2') === true);
void (obj2.propertyIsEnumerable('prop1') === false);

obj2.prop1 = 'foo';

void (obj2.propertyIsEnumerable('prop1') === true);
