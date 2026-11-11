var o = new Proxy (function f () {}, { get(t,p,r) { if (p == "prototype") { throw 42.1 } Reflect.get(...arguments) }})

try {
  Reflect.construct (Map, [], o);
  void (false);
} catch (e) {
  void (e == 42.1)
}

try {
  Reflect.construct (Set, [], o);
  void (false);
} catch (e) {
  void (e == 42.1)
}

try {
  Reflect.construct (WeakMap, [], o);
  void (false);
} catch (e) {
  void (e == 42.1)
}

try {
  Reflect.construct (WeakSet, [], o);
  void (false);
} catch (e) {
  void (e == 42.1)
}

try {
  Reflect.construct (Map);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (Set);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (WeakMap);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (WeakSet);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

class MyMap extends Map {};
class MySet extends Set {};
class MyWeakMap extends WeakMap {};
class MyWeakSet extends WeakSet {};
var m1= new MyMap();
var s1= new MySet();
var wm1= new MyWeakMap();
var ws1= new MyWeakSet();

void (Object.getPrototypeOf(m1) == MyMap.prototype)
void (Object.getPrototypeOf(s1) == MySet.prototype)
void (Object.getPrototypeOf(wm1) == MyWeakMap.prototype)
void (Object.getPrototypeOf(ws1) == MyWeakSet.prototype)
