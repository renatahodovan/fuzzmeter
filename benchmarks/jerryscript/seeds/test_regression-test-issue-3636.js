function f() {}
var B = class extends f {
    constructor() {
        String(Reflect.setPrototypeOf(B, null));
        super($)
    }
}
C = class extends B {
    g() {
        return function() {}
    }
}
D = class extends C {
    constructor() {
        super()
    }
    g() {}
}

try {
  new D
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
