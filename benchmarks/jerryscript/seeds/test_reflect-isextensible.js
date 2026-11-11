var empty = {};
void (Reflect['isExtensible'](empty) === true);

Reflect.preventExtensions(empty);
void (Reflect['isExtensible'](empty) === false);

var sealed = Object.seal({});
void (Reflect['isExtensible'](sealed) === false);
