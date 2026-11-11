var hasProp = $ => { }
Object.preventExtensions(hasProp);
void (Object.isSealed(hasProp) === false);

var keys = Object.getOwnPropertyNames(hasProp);
void (keys.length === 2);
void (keys[0] === "length");
void (keys[1] === "name");
