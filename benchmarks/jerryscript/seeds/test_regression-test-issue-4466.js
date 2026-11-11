var called_get = false;
var targetProxy = new Proxy({}, {
  getOwnPropertyDescriptor: function(target, key) {
    throw new URIError("Generate error");
  }
});

var px = new Proxy(targetProxy, {
  get: function(target, key) {
    called_get = true;
    return { debug: 1 };
  }
});

try {
  px.abc;
  void (false);
} catch (ex) {
  void (ex instanceof URIError);
  void (called_get === true);
}
