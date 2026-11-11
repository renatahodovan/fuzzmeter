var Base = function() {}.bind();
Object.defineProperty(Base, 'prototype', {
    get: function() {
        return Int8Array + Function
    }
});

try {
  class C extends Base {}
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
