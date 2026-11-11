class A {
  constructor() {
    var hasProp = $ => {}
    Object.preventExtensions(hasProp);
    void (Object.isSealed(hasProp) === false);
  }
  super() {
    $: $
  }
}
class B extends A {
  constructor() {
    super() (super.super)
  }
}

try {
  new B;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
