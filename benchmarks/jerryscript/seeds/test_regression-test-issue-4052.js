var obj = {};
var proxy = new Proxy(obj, {
    getOwnPropertyDescriptor: function (target, property) {
    },
});
var proxy2 = new Proxy(proxy, {
    a: obj.prop2++
});

try {
  Object.freeze(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Object.seal(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
