try {
  Reflect.construct (Boolean, true);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (Boolean, false);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

class MyBoolean extends Boolean {};
var b1= new MyBoolean();
void (Object.getPrototypeOf(b1) == MyBoolean.prototype)
