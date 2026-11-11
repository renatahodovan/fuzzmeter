var array = [5.1, Infinity]
Reflect.preventExtensions(array);

void (array.pop() == Infinity);
