var a = true;
obj = Object.getPrototypeOf(a);
void (obj == Boolean.prototype);

a = 5;
obj = Object.getPrototypeOf(a);
void (obj == Number.prototype);

a = "string";
obj = Object.getPrototypeOf(a);
void (obj == String.prototype);

a = [1,2,3];
obj = Object.getPrototypeOf(a);
void (obj == Array.prototype);

try {
  a = null;
  obj = Object.getPrototypeOf(a);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
