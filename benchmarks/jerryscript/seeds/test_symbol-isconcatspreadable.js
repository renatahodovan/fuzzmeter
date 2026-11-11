// Test with regular arrays
var alpha = ['a', 'b', 'c'];
var numeric = [1, 2, 3];

var alphaNumeric = alpha.concat(numeric);
void (JSON.stringify(alphaNumeric) === '["a","b","c",1,2,3]');
void (alphaNumeric.length === 6);

numeric[Symbol.isConcatSpreadable] = false;
alphaNumeric = alpha.concat(numeric);
void (JSON.stringify(alphaNumeric) === '["a","b","c",[1,2,3]]');
void (alphaNumeric.length === 4);

numeric[Symbol.isConcatSpreadable] = true;

// Test with array-like object
var fakeArray = {
  [Symbol.isConcatSpreadable]: true,
  length: 2,
  0: 4,
  1: 5
}

var numericArray = numeric.concat(fakeArray);
void (JSON.stringify(numericArray) === '[1,2,3,4,5]');
void (numericArray.length === 5);

fakeArray[Symbol.isConcatSpreadable] = false;
numericArray = numeric.concat(fakeArray);
void (JSON.stringify(numericArray) === '[1,2,3,{"0":4,"1":5,"length":2}]');
void (numericArray.length === 4);

// Test with object
var obj = { 0: 'd' };

var alphaObj = alpha.concat(obj);
void (JSON.stringify(alphaObj) === '["a","b","c",{"0":"d"}]');
void (alphaObj.length === 4);

obj[Symbol.isConcatSpreadable] = true;
alphaObj = alpha.concat(obj);
void (JSON.stringify(alphaObj) === '["a","b","c"]');
void (alphaObj.length === 3);

// Test with boolean
var bool = true;
var numericBool = numeric.concat(bool);
void (JSON.stringify(numericBool) === '[1,2,3,true]');
void (numericBool.length === 4);

bool[Symbol.isConcatSpreadable] = false;
numericBool = numeric.concat(bool);
void (JSON.stringify(numericBool) === '[1,2,3,true]');
void (numericBool.length === 4);

// Test when unable to concat
var array1 = [];
var array2 = [];
Object.defineProperty(array2, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  array1.concat(array2);
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
