var obj = {};
var array = ["foo", 19, "bar", obj, "foo", 29, "baz"];

var index = array.indexOf("foo");
void (index === 0);
void (array[index] === "foo");

void (array.indexOf("foo", 1) === 4);
void (array.indexOf("foo", 5) === -1);

var index = array.indexOf("baz");
void (index === 6);
void (array[index] === "baz");

void (array.indexOf("baz", 7) === -1);

var index = array.indexOf(obj);
void (index === 3);
void (array[index] === obj);

void (array.indexOf("foo", NaN) === 0);
void (array.indexOf("foo", Infinity) === -1);
void (array.indexOf("foo", -Infinity) === 0);

void ([true].indexOf(true, -0) === 0);

// Checking behavior when length is zero
var obj = { indexOf : Array.prototype.indexOf, length : 0 };
void (obj.indexOf("foo") === -1);

// Checking behavior when start index >= length
var arr = [11, 22, 33, 44];
void (arr.indexOf(44, 4) === -1);

var fromIndex = {
  toString: function () {
    return {};
  },

  valueOf: function () {
    return {};
  }
};

try {
  [0, 1].indexOf(1, fromIndex);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Checking behavior when unable to get length
var obj = { indexOf : Array.prototype.indexOf}
Object.defineProperty(obj, 'length', { 'get' : function () { throw new ReferenceError ("foo"); } });

try {
  obj.indexOf("bar");
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = { indexOf : Array.prototype.indexOf, length : 1}
Object.defineProperty(obj, '0', { 'get' : function () { throw new ReferenceError ("foo"); } });

try {
  obj.indexOf("bar");
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Remove the buffer
var array = [1, 2, 3, 4, 5];
var value = array.indexOf(4, {
    valueOf: function() {
        array.length = 0;
    }
})

void (value === -1);

// Extend the buffer
var array = [1, 2, 3];
var value = array.indexOf(2, {
    valueOf: function() {
        array.length = 5;
    }
})

void (value === 1);

// Reduce the buffer
var array = [1, 2, 3, 4, 5, 6, 7];
var value = array.indexOf(6, {
    valueOf: function() {
        array.length = 5;
    }
})

void (value === -1);
