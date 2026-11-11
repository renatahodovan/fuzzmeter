var target = {}
var handler = {};
var proxy = new Proxy(target, handler);

var revocable = Proxy.revocable(target, handler);
revocable.revoke();
var rev_proxy = revocable.proxy;

try {
  Proxy(target, handler);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  new Proxy(undefined, undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  new Proxy(rev_proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* In ES11+ the standard changed revoked proxy is a valid input for a new Proxy */
var proxy_rev_handler = new Proxy({}, rev_proxy);
var proxy_rev_target_Br = new Proxy(rev_proxy, {});
