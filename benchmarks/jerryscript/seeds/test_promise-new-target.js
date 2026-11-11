try {
  Reflect.construct (Promise);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

class MyPromise extends Promise {};

var p1= new MyPromise(function(){});
void (Object.getPrototypeOf(p1) == MyPromise.prototype)
