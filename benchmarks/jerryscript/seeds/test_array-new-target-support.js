function F (){}
var obj = Reflect.construct (Array, [], F);
obj[2] = 'foo';
void (obj.length === 3 && obj instanceof F);

try {
  Reflect.construct (Array, [-1], F);
} catch (e) {
  void (e instanceof RangeError);
}

var o = new Proxy (function f () {}, { get (t,p,r) { if (p == "prototype") { throw "Kitten" } Reflect.get (...arguments) }})

try {
  Reflect.construct (Array, [], o)
} catch (e) {
  void (e === "Kitten");
}
