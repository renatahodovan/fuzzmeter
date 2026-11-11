var target = function() {};
var handler = {
    get() {
        if ($);
    }
};

var o = new Proxy(target, handler);

try {
  Reflect.construct(Function, ['c'], o);
  void (false);  
} catch (e) {
  void (e instanceof ReferenceError);
}
