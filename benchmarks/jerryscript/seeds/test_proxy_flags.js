var target_called = 0;
function target_method() {
  target_called++;
}

var proxy_revocable_function = Proxy.revocable(target_method, {})
var proxy_function = proxy_revocable_function.proxy;

/* Test Proxy IsCallable(target) */
/* The proxy target should have a function type. */
void (typeof(proxy_function) === "function");

/* The proxy can be called with new */
var new_obj = new proxy_function()
void (new_obj instanceof target_method);
void (target_called === 1);

/* Test Proxy IsConstructor(target) */
/* Array.from tries to use the "this" value as constructor. */
var array_result = Array.from.call(proxy_function, [1, 2, 3]);
void (Array.isArray(array_result) === false);
void (target_called === 2);

proxy_revocable_function.revoke();

/* Test Proxy IsCallable(target) if the proxy is revoked. */
/* After the proxy was revoked the type is still function. */
void (typeof(proxy_function) === "function");

/* After the proxy was revoked the constructor should not be called
 * and an error should be reported
 */
try {
  new proxy_function();
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}

void (target_called === 2);

/* Test Proxy IsConstructor(target) if the proxy is revoked. */
/* Array.from tries to use the "this" value as constructor and as the
 * proxy is revoked the constructor call should fail.
 * The IsConstructor(proxy_function) is still true.
 */
try {
  Array.from.call(proxy_function, [1, 2, 3]);
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}

void (target_called === 2);
