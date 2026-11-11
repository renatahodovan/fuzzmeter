var target = function () {};
var handler = { get (name) {
  return 5;
}};

var revocable = Proxy.revocable(target, handler);

var proxy = revocable.proxy;

void (proxy.a === 5);

revocable.revoke();

try {
  proxy.a;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Proxy.revocable();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Proxy.revocable(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var p1 = Proxy.revocable({}, proxy);
p1.a = 3;
void (p1.a == 3);

var p2 = Proxy.revocable(proxy, {});
p2.b = 43;
void (p2.b == 43);

void (typeof(target.a) === "undefined");
void (typeof(target.b) === "undefined");

// Try accessing the "a" property again, it should fail
try {
  proxy.a;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
