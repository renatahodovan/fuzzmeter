void (Array.isArray([]) === true);
void (Array.isArray([1]) === true);
void (Array.isArray(new Array()) === true);
void (Array.isArray(new Array('a', 'b', 'c', 'd')) === true);
void (Array.isArray(new Array(3)) === true);
void (Array.isArray(Array.prototype) === true);
void (Array.isArray(new Proxy([], {})) === true);

void (Array.isArray() === false);
void (Array.isArray({}) === false);
void (Array.isArray(null) === false);
void (Array.isArray(undefined) === false);
void (Array.isArray(17) === false);
void (Array.isArray('Array') === false);
void (Array.isArray(true) === false);
void (Array.isArray(false) === false);
void (Array.isArray(new Uint8Array(32)) === false);
void (Array.isArray({ __proto__: Array.prototype }) === false);

var revocable = Proxy.revocable ({}, {});
var proxy = revocable.proxy;
revocable.revoke();

try {
  Array.isArray(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var revocable = Proxy.revocable ([], {});
var proxy = revocable.proxy;

void (Array.isArray(proxy) === true);
