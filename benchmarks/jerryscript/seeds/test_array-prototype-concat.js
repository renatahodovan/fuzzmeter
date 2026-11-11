var array = ["foo", [], Infinity, 4]
var new_arr = array.concat();

void (new_arr.length === array.length)
for (i = 0; i < array.length; i++) {
  void (array[i] === new_arr[i]);
}

var obj = { concat : Array.prototype.concat };
var arr1 = ["Apple", 6, "Peach"];
var arr2 = [obj, "Cherry", "Grape"];

var new_array = obj.concat(arr1);
void (new_array.length === 4);
void (new_array[0] === obj);
void (new_array[1] === "Apple");
void (new_array[2] === 6);
void (new_array[3] === "Peach");

var new_array = arr1.concat(arr2, obj, 1);

void (new_array.length === 8);
void (new_array[0] === "Apple");
void (new_array[1] === 6);
void (new_array[2] === "Peach");
void (new_array[3] === obj);
void (new_array[4] === "Cherry");
void (new_array[5] === "Grape");
void (new_array[6] === obj);
void (new_array[7] === 1);

var arr1 = [1,2];
var arr2 = [4,5,6,7,8];
var arr3 = [,,9,10];
var arr4 = [];
var expected = [1,2,4,5,6,7,8,,,9,10];

var result = arr1.concat(arr2, arr3, arr4);

void (result.length === expected.length)
for (i = 0; i < result.length; i++) {
  void (result[i] === expected[i]);
}

var arr1 = [];
arr1.length = 2;
var arr2 = [];
arr2.length = 3;
void (arr1.concat(arr2).length === arr1.length + arr2.length);

// Checking behavior when unable to get element
var arr = []
Object.defineProperty(arr, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });
arr.length = 1;

try {
  arr.concat();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

/* ES v5.1 15.4.4.4.5.
   Checking behavior when unable to get element from a given array */
arr1 = [];
arr2 = [];
arr3 = [];
Object.defineProperty(arr2, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  arr1.concat(arr2, arr3);
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
