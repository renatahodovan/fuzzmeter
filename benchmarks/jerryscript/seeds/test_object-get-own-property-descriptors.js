var object = {};
var symbol = Symbol("symbol");

function getter() { return 2; }
function setter(value) {}

// Append a symbol property.
object[symbol] = "symbol";

Object.defineProperties(object, {
  "foo" : {
    get: getter,
    set: setter,
    enumerable: true,
    configurable: true,
  },
  "bar": {
    value: "bar",
    writable: true,
    enumerable: false,
    configurable: true,
  },
  "baz": {
    value: undefined,
    writable: false,
    enumerable: true,
    configurable: false,
  },
});

var descriptors = Object.getOwnPropertyDescriptors(object);

// All the descriptor keys should be enumerable.
var keys = Object.keys(descriptors);
var names = Object.getOwnPropertyNames(descriptors);
var symbols = Object.getOwnPropertySymbols(descriptors);

void (keys.length === names.length);
void (symbols.length === 1);

for (var idx = 0; idx < keys.length; idx++) {
  void (keys[idx] === names[idx]);
}

void (descriptors[symbol].value === "symbol");

void (descriptors["foo"].get === getter);
void (descriptors["foo"].set === setter);
void (descriptors["foo"].enumerable === true);
void (descriptors["foo"].configurable === true);

void (descriptors["bar"].value === "bar");
void (descriptors["bar"].writable === true);
void (descriptors["bar"].enumerable === false);
void (descriptors["bar"].configurable === true);

void (descriptors["baz"].value === undefined);
void (descriptors["baz"].writable === false);
void (descriptors["baz"].enumerable === true);
void (descriptors["baz"].configurable === false);

// Compare getOwnPropertyDescriptor and getOwnPropertyDescriptors.
for (let i of Object.getOwnPropertyNames(object)) {
  let lhs = JSON.stringify(Object.getOwnPropertyDescriptor(object, i));
  let rhs = JSON.stringify(descriptors[i]);

  void (lhs === rhs);
}

var array_desc = Object.getOwnPropertyDescriptors(Array);
void (array_desc.prototype.value === Array.prototype);
void (array_desc.prototype.writable === false);
void (array_desc.prototype.configurable === false);
void (array_desc.prototype.enumerable === false);

try {
  Object.getOwnPropertyDescriptors(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

var proxy_get_desc_handler = new Proxy(object, {
  getOwnPropertyDescriptor(target, prop) {
    throw new Error("Error");
  }
});

var proxy_own_keys_handler = new Proxy(object, {
  ownKeys: 42,
});

try {
  Object.getOwnPropertyDescriptors(proxy_get_desc_handler);
  void (false);
} catch(e) {
  void (e instanceof Error);
}

try {
  Object.getOwnPropertyDescriptors(proxy_own_keys_handler);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}
