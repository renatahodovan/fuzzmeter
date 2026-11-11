// New objects are extensible.
var empty = {};
void (Object.isExtensible(empty) === true);

// ...but that can be changed.
Object.preventExtensions(empty);
void (Object.isExtensible(empty) === false);

// Sealed objects are by definition non-extensible.
var sealed = Object.seal({});
void (Object.isExtensible(sealed) === false);

// Frozen objects are also by definition non-extensible.
var frozen = Object.freeze({});
void (Object.isExtensible(frozen) === false);
