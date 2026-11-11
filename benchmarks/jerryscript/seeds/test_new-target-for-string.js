try {
  Reflect.construct (String, "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (String, "randomText");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

class MyString extends String {};
var s1= new MyString();

void (Object.getPrototypeOf(s1) == MyString.prototype)
