// Test with regular inputs
var array1 = Array.of(1, 2, 3, 4, 5);
void (array1.length === 5);
void (array1[2] === 3);

// Test with no input
var array2 = Array.of();
void (array2.length === 0);
void (array2[0] === undefined);

// Test when an input is another array
var array3 = Array.of(array1, 6, 7);
void (array3.length === 3);
void (array3[0] instanceof Array);
void (array3[0][3] === 4);
void (array3[2] === 7);

// Test with undefined
var array4 = Array.of(undefined);
void (array4.length === 1);
void (array4[0] === undefined);

// Test when input is an object
var obj = {
  0: 0,
  1: 1
};

var array5 = Array.of(obj, 2, 3);
void (array5[0] instanceof Object);
void (array5[0][0] === 0);
void (array5[0][1] === 1);
void (array5[2] === 3);

// Test with array holes
var array6 = Array.of.apply(null, [,,undefined]);
void (array6.length === 3);
void (array6[0] === undefined);

// Test with another class
var hits = 0;
function Test() {
    hits++;
}
Test.of = Array.of;

hits = 0;
var array6 = Test.of(1, 2);
void (hits === 1);
void (array6.length === 2);
void (array6[1] === 2);

// Test with bounded builtin function
var boundedBuiltinFn = Array.of.bind(Array);
var array7 = Array.of.call(boundedBuiltinFn, boundedBuiltinFn);
void (array7.length === 1);
void (array7[0] === boundedBuiltinFn);

// Test superficial features
var desc = Object.getOwnPropertyDescriptor(Array, "of");
void (desc.configurable === true);
void (desc.writable === true);
void (desc.enumerable === false);
void (Array.of.length === 0);
