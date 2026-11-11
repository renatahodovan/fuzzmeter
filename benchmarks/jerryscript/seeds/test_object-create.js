// Example where we create an object with a couple of sample properties.
// (Note that the second parameter maps keys to *property descriptors*.)
var o = Object.create(Object.prototype, {
  // foo is a regular 'value property'
  foo: { writable: true, configurable: true, value: 'hello' },
  // bar is a getter-and-setter (accessor) property
  bar: {
    configurable: false,
    get: function() { return 10; },
    set: function(value) { console.log('Setting `o.bar` to', value); }
  }
});

// create a new object whose prototype is a new, empty object
// and a adding single property 'p', with value 42
var o = Object.create({}, { p: { value: 42 } });
// by default properties ARE NOT writable, enumerable or configurable:
o.p = 24;
void (o.p === 42);

// to specify an ES3 property
var o2 = Object.create({}, {
  p: {
    value: 42,
    writable: true,
    enumerable: true,
    configurable: true
  }
});

void (o2.p === 42);

// Shape - superclass
function Shape() {
  this.x = 0;
  this.y = 0;
}

// superclass method
Shape.prototype.move = function(x, y) {
  this.x += x;
  this.y += y;
};

// Rectangle - subclass
function Rectangle() {
  Shape.call(this); // call super constructor.
}

// subclass extends superclass
Rectangle.prototype = Object.create(Shape.prototype);
Rectangle.prototype.constructor = Rectangle;

var rect = new Rectangle();

void (rect instanceof Rectangle);
void (rect instanceof Shape);
rect.move(1, 1);
void (rect.x === 1)
void (rect.y === 1);

var obj = {
  protoFunction: function() {
    return 3;
  }
};

Object.defineProperties(obj, {
  "foo": {
    value: 42,
    writable: true,
  },
  "a": {
    value: "b",
    configurable: true
  },
  "bar": {
    get: function() {
      return this.foo;
    },
  },
});

var obj2 = Object.create(obj);

void (obj2.protoFunction() === 3);
void (obj2.foo === 42);
void (obj2.a === "b");
void (obj2.bar === 42);
void (Object.getPrototypeOf (obj2) === obj);


var props = {
    prop1: {
        value: 1,
    },
    hey: function () {
        return "ho";
    }
};

var obj3 = Object.create(obj, props);
void (obj3.prop1 === 1);
void (obj3.protoFunction() === 3);
try {
  void (obj3.hey === undefined);
  obj3.hey();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Create an object with null as prototype
var obj = Object.create(null)
void (typeof (obj) === "object");
void (Object.getPrototypeOf (obj) === null);

try {
    Object.create()
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}

try {
    Object.create(undefined)
    void (false);
} catch (e) {
    void (e instanceof TypeError);
}
