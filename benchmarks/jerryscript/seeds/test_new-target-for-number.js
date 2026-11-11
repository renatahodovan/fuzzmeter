try {
  Reflect.construct (Number);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (Number, 1);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

class MyNumber extends Number {};
var n1= new MyNumber();

void (Object.getPrototypeOf(n1) == MyNumber.prototype)
