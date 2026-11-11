void (Array.prototype.includes.length === 1);
void (Array.prototype.includes.name === "includes");

var num_arr = [1, 2, 3,,4, 5];
var str_arr = ['foo', 'bar', 'baz', NaN, 'foo'];
var obj = {};
var obj_arr = [1, obj, 2];
var empry_arr = [];

void (num_arr.includes(3) === true);
void (num_arr.includes(3, 4) === false);
void (num_arr.includes(3, -5) === true);
void (num_arr.includes(undefined) === true);
void (num_arr.includes(3, Infinity) === false);
void (num_arr.includes(3, -0) === true);
void (str_arr.includes(NaN) === true);
void (str_arr.includes('foo', 4) === true);
void (str_arr.includes('f') === false);
void (obj_arr.includes(obj) === true);
void (obj_arr.includes({}) === false);
void (empry_arr.includes() === false);
void (empry_arr.includes(3) === false);
void ([undefined].includes() === true);

Object.defineProperty(num_arr, "1", { get: function() {throw 42}});

try {
  num_arr.includes(4);
  void (false);
} catch (e) {
  void (e === 42);
}

var sym = Symbol('foo');

try {
  num_arr.includes(3, sym);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Remove the buffer
var array = [1, 2, 3, 4, 5];
var found = array.includes(4, {
    valueOf: function() {
        array.length = 0;
    }
})

void (found === false);

// Extend the buffer
var array = [1, 2, 3];
var found = array.includes(2, {
    valueOf: function() {
        array.length = 5;
    }
})

void (found === true);

// Reduce the buffer
var array = [1, 2, 3, 4, 5, 6, 7];
var found = array.includes(6, {
    valueOf: function() {
        array.length = 5;
    }
})

void (found === false);
