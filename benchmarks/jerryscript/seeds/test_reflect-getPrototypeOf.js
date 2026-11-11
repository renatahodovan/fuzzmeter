void (Reflect['getPrototypeOf']({}) === Object.prototype);
void (Reflect['getPrototypeOf'](Object.create(null)) === null);
void (Reflect['getPrototypeOf'](Object.prototype) === null);

try {
  Reflect.getPrototypeOf();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.getPrototypeOf("str");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
