var obj;
var desc;

obj = { bar: 42 };
desc = Object.getOwnPropertyDescriptor (obj, 'bar');
// desc is { configurable: true, enumerable: true, value: 42, writable: true }
void (desc.value === 42);
void (desc.configurable);
void (desc.writable);
void (desc.enumerable);

obj = { "foo": "bar" };
desc = Object.getOwnPropertyDescriptor (obj, 'foo');
void (desc.value === "bar");

obj = {};
Object.defineProperty (obj, 'baz', { value: 8675309, writable: false, enumerable: false });
desc = Object.getOwnPropertyDescriptor (obj, 'baz');
// desc is { value: 8675309, writable: false, enumerable: false, configurable: false }
void (desc.value === 8675309);
void (!desc.configurable);
void (!desc.writable);
void (!desc.enumerable);

obj = { "0.00001": 1 };
desc = Object.getOwnPropertyDescriptor (obj, 1e-5);
void (desc.value === 1);

obj = { "123": 1 };
desc = Object.getOwnPropertyDescriptor (obj, 123);
void (desc.value === 1);

obj = { "undefined": 1 };
var desc1 = Object.getOwnPropertyDescriptor (obj, undefined);
var desc2 = Object.getOwnPropertyDescriptor (obj, "undefined");
void (desc1.value === 1 && desc2.value === 1);

obj = { "0": 1 };
desc = Object.getOwnPropertyDescriptor (obj, -0);
void (desc.value === 1);

obj = { "Hellobj": 42 };
desc = Object.getOwnPropertyDescriptor (obj, new String ("Hellobj"));
void (desc.value === 42);

obj = {};
desc = Object.getOwnPropertyDescriptor (obj, 'baz');
void (desc === undefined);

obj = { get foo() { return obj.bar; }, set foo(a) { obj.bar = a; }, bar: 0 };
desc = Object.getOwnPropertyDescriptor(obj, 'foo');
// d is { configurable: true, enumerable: true, get: /*the getter function*/, set: /*the setter function*/ }
void (typeof(desc.get) === 'function');
void (typeof(desc.set) === 'function');
void (desc.configurable);
void (desc.enumerable);
void (obj.foo === 0)

var array_desc = Object.getOwnPropertyDescriptor(Array, "prototype");
void (array_desc.configurable === false);
void (array_desc.writable === false);
void (array_desc.enumerable === false);

var obj_undef;
try {
    Object.getOwnPropertyDescriptor (obj_undef, "fail");
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
