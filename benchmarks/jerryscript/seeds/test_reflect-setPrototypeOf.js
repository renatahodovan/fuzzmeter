var object1 = {};

void (Reflect.setPrototypeOf(object1, Object.prototype) === true);
void (Reflect.setPrototypeOf(object1, null) === true);

var object2 = {};
void (Reflect.setPrototypeOf(Object.freeze(object2), null) === false);
