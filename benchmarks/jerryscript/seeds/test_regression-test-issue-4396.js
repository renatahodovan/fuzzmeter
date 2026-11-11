function demo() {
}

var proxy = new Proxy(demo, {});
var weakset = new WeakSet();

/* Internal: WeakSet adds an extra internal property to the proxy object. */
weakset.add(proxy);
