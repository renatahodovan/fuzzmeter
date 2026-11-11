var obj = [];

Object.defineProperty (obj, "prop", {
    value: 2010,
    writable: true,
    enumerable: true,
    configurable: false
});

void (obj.hasOwnProperty ("prop"));
function getFunc() {
    return 20;
}

try {
    Object.defineProperty (obj, "prop", {
        get: getFunc
    });
    void (false);
} catch (e) {
    void (e instanceof TypeError);
    var desc = Object.getOwnPropertyDescriptor (obj, "prop");
    void (desc.value === 2010);
    void (typeof (desc.get) === 'undefined');
}

obj = {};
var setter = function () {};

Object.defineProperty(obj, "prop", {
    set: setter,
    configurable: true
});

var desc1 = Object.getOwnPropertyDescriptor(obj, "prop");

Object.defineProperty(obj, "prop", {
    set: undefined
});

var desc2 = Object.getOwnPropertyDescriptor(obj, "prop");
void (desc1.set === setter && desc2.set === undefined);

obj = {};

/* This error is thrown even in non-strict mode. */
Object.defineProperty(obj, 'f', {
  set: function(value) { throw 234; },
});

try {
  obj.f = 5;
  void (false);
} catch (err) {
  void (err === 234);
}

try {
  Object.defineProperty(42, "prop", {
      set: undefined
  });
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
