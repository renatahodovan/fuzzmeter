var object1 = {};

void (Reflect['isExtensible'](object1) === true);

Reflect.preventExtensions(object1);
void (Reflect['isExtensible'](object1) === false);
