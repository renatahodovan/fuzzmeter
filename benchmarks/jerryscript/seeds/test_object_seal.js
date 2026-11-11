var obj = {
  prop: function() {},
  foo: 'bar'
};
// New properties may be added, existing properties may be changed or removed.
obj.foo = 'baz';
obj.lumpy = 'woof';
delete obj.prop;

var o = Object.seal(obj);

void (o === obj);
void (Object.isSealed (obj) === true);

// Changing property values on a sealed object still works.
obj.foo = 'quux';
void (obj.foo === 'quux');
// But you can't convert data properties to accessors, or vice versa.
try {
    Object.defineProperty(obj, 'foo', { get: function() { return 42; } }); // throws a TypeError
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}

// Now any changes, other than to property values, will fail.
obj.quaxxor = 'the friendly duck'; // silently doesn't add the property
delete obj.foo; // silently doesn't delete the property

void (obj.quaxxor === undefined);
void (obj.foo === 'quux')

try {
    // Attempted additions through Object.defineProperty will also throw.
    Object.defineProperty (obj, 'ohai', { value: 17 }); // throws a TypeError
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}

try {
    Object.defineProperties (obj, { 'ohai' : { value: 17 } });
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}

Object.defineProperty (obj, 'foo', { value: 'eit' });
void (obj.foo === 'eit')

// Objects aren't sealed by default.
var empty = {};
void (Object.isSealed (empty) === false);

// If you make an empty object non-extensible, it is vacuously sealed.
Object.preventExtensions (empty);
void (Object.isSealed (empty) === true);

// The same is not true of a non-empty object, unless its properties are all non-configurable.
var hasProp = { fee: 'fie foe fum' };
Object.preventExtensions (hasProp);
void (Object.isSealed (hasProp) === false);

// But make them all non-configurable and the object becomes sealed.
Object.defineProperty (hasProp, 'fee', { configurable: false });
void (Object.isSealed (hasProp) === true);

// The easiest way to seal an object, of course, is Object.seal.
var sealed = {};
Object.seal (sealed);
void (Object.isSealed (sealed) === true);
