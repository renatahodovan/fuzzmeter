var handler = {
  get: function(target, key) {
    void (typeof(target) === 'function');
    void (key === 'dummy');
    return 42;
  }
};

try {
  throw new Proxy(Function(), handler);
  void (false);
} catch (ex) {
  /* 'ex' is the Proxy */
  void (typeof(ex) === 'function');
  void (ex.dummy === 42);
}

try {
  throw new Proxy(EvalError(), { });
} catch (ex) {
  void (ex instanceof EvalError);
}
