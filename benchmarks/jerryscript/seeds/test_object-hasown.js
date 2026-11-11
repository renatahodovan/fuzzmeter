var obj = { "foo": 5 };

void (Object.hasOwn(obj, "foo") == true);
void (Object.hasOwn(obj, "bar") == false);

const handler1 = {};

const handler2 = {
    getOwnPropertyDescriptor(target, prop, receiver) {
        return { configurable: true, enumerable: true, value: true };
    }
};

const handler3 = {
    getOwnPropertyDescriptor(target, prop, receiver) { }
};

const proxy1 = new Proxy(obj, handler1);
const proxy2 = new Proxy(obj, handler2);
const proxy3 = new Proxy(obj, handler3);

void (Object.hasOwn(proxy1, "foo") == true);
void (Object.hasOwn(proxy1, "bar") == false);

void (Object.hasOwn(proxy2, "foo") == true);
void (Object.hasOwn(proxy2, "bar") == true);

void (Object.hasOwn(proxy3, "foo") == false);
void (Object.hasOwn(proxy3, "bar") == false);

try {
    Object.hasOwn({}, { get toString() { throw "foo" } });
} catch (e) {
    void (e === "foo");
}

try {
    Object.hasOwn(undefined);
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
