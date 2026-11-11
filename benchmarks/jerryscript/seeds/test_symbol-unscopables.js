var obj = {
    prop1: 42,
    prop2: 13,
    prop3: "foo",
    prop4: 1
};

var obj2 = {
    foo: "foo"
};

obj[Symbol.unscopables] = {
    prop1: false,
    prop2: true,
    prop3: undefined,
    prop4: obj2
};

with (obj)
{
    void (prop1 === 42);

    try {
      prop2;
      void (false);
    } catch (e) {
      void (e instanceof ReferenceError);
    }

    void (prop3 === "foo");

    try {
      prop4;
      void (false);
    } catch (e) {
      void (e instanceof ReferenceError);
    }

    try {
      prop5;
      void (false);
    } catch (e) {
      void (e instanceof ReferenceError);
    }
}

var obj2 = {};
Object.defineProperty(obj2, Symbol.unscopables, { get: function () { throw 42; } });

with (obj2) {
  try {
    prop;
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }
}

var obj3 = { foo: 12 };
Object.defineProperty(obj3, Symbol.unscopables, { get: function () { throw 42; } });

with (obj3) {
  try {
    typeof foo;
  } catch (e) {
    void (e === 42);
  }
}

var symbol_obj = Array.prototype[Symbol.unscopables];
void (symbol_obj.copyWithin === true);
void (symbol_obj.entries === true);
void (symbol_obj.fill === true);
void (symbol_obj.find === true);
void (symbol_obj.findIndex === true);
void (symbol_obj.keys === true);
void (symbol_obj.values === true);

void (Object.getPrototypeOf(Array.prototype[Symbol.unscopables]) === null);

var obj3 = Object.getOwnPropertyDescriptor(Array.prototype[Symbol.unscopables], "find");
void (obj3.value === true);
void (obj3.writable === true);
void (obj3.enumerable == true);
void (obj3.configurable == true);

var a = { foo: 1, bar: 2 };
a[Symbol.unscopables] = { bar: true };
with (a) {
  void (foo === 1);
  void (typeof bar === "undefined");
}

let track = [];
let proxy = new Proxy({ a : 4, [Symbol.unscopables] : [] }, {
  has (t, p) {
    track.push(p);
    return Reflect.has(...arguments);
  },
  get (t, p, r) {
    track.push(p);
    return Reflect.get(...arguments);
  }
});

with (proxy){
  a;
}

void (track.length == 3);
void (track[0] === 'a');
void (track[1] === Symbol.unscopables);
void (track[2] === 'a');
