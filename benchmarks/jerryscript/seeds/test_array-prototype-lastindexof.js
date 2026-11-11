// This test will not pass on FLOAT32 due to precision issues

var obj = {};
var array = ["foo", 19, "bar", obj, "foo", 29, "baz"];

var index = array.lastIndexOf("foo");
void (index === 4);
void (array[index] === "foo");

void (array.lastIndexOf("foo", 3) === 0);
void (array.lastIndexOf("foo", -8) === -1);

var index = array.lastIndexOf("baz");
void (index === 6);
void (array[index] === "baz");

void (array.lastIndexOf("baz", -2) === -1);

var index = array.lastIndexOf(obj);
void (index === 3);
void (array[index] === obj);

void (array.lastIndexOf("foo", NaN) === 0);
void (array.lastIndexOf("foo", Infinity) === 4);
void (array.lastIndexOf("foo", -Infinity) === -1);

var arr = [];
arr[4294967294] = "foo";
void (arr.lastIndexOf("foo", -1) === 4294967294)

var arr = [1,2];
void (arr.lastIndexOf(2, undefined) === -1);
void (arr.lastIndexOf(2) === 1);

// Checking behavior when unable to get length
var obj = { lastIndexOf : Array.prototype.lastIndexOf}
Object.defineProperty(obj, 'length', { 'get' : function () { throw new ReferenceError ("foo"); } });

try {
  obj.lastIndexOf("bar");
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to get element
var obj = { lastIndexOf : Array.prototype.lastIndexOf, length : 1}
Object.defineProperty(obj, '0', { 'get' : function () { throw new ReferenceError ("foo"); } });

try {
  obj.lastIndexOf("bar");
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Remove the buffer
var array = [1, 2, 3, 4, 5];
var value = array.lastIndexOf(4, {
    valueOf: function() {
        array.length = 0;
    }
})

void (value === -1);

// Extend the buffer
var array = [1, 2, 3];
var value = array.lastIndexOf(1, {
    valueOf: function() {
        array.length = 5;
    }
})

void (value === 0);

// Reduce the buffer
var array = [1, 2, 3, 4, 5, 6, 7];
var value = array.indexOf(5, {
    valueOf: function() {
        array.length = 2;
    }
})

void (value === -1);
