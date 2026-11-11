void (JSON.stringify (Object.getOwnPropertyNames("hello")) === '["0","1","2","3","4","length"]');

var n = Object.assign(42, {a: "str"});
void (n instanceof Number);
void (n.valueOf() === 42);
void (n.a === "str");

void (JSON.stringify (Object.getOwnPropertySymbols("hello")) === '[]');

void (JSON.stringify (Object.keys("str")) === '["0","1","2"]');

var d = Object.getOwnPropertyDescriptor("hello", '1');
void (d.value === "e");
void (d.writable === false);
void (d.enumerable === true);
void (d.configurable === false);

void (Object.seal(42) === 42);
void (Object.seal("a") === "a");
void (Object.seal(undefined) === undefined);
void (Object.seal() === undefined);

void (Object.isSealed(42) === true);
void (Object.isSealed("a") === true);
void (Object.isSealed(undefined) === true);
void (Object.isSealed() === true);

void (Object.freeze(42) === 42);
void (Object.freeze("a") === "a");
void (Object.freeze(undefined) === undefined);
void (Object.freeze() === undefined);

void (Object.isFrozen(42) === true);
void (Object.isFrozen("a") === true);
void (Object.isFrozen(undefined) === true);
void (Object.isFrozen() === true);

void (Object.preventExtensions(42) === 42);
void (Object.preventExtensions("a") === "a");
void (Object.preventExtensions(undefined) === undefined);
void (Object.preventExtensions() === undefined);

void (Object.isExtensible(42) === false);
void (Object.isExtensible("a") === false);
void (Object.isExtensible(undefined) === false);
void (Object.isExtensible() === false);
