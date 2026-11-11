var arrow_is_available = false;

try {
  void (eval ("(f => 5) ()") === 5);
  arrow_is_available = true;
} catch (e) {
  void (e instanceof SyntaxError);
}

var array1 = [5, 12, 0, 8, 130, 44];

function bigger_than_10 (element) {
  return element > 10;
}

void (array1.find (bigger_than_10) === 12);

function less_than_0 (element) {
  if (element == 0) {
    throw new Error ("zero");
  }
  return element < 0;
}

try {
  array1.find (less_than_0);
  void (false);
} catch (e) {
  void (e instanceof Error);
  void (e.message === "zero");
}

var inventory = [
    {name: 'apples', quantity: 2},
    {name: 'bananas', quantity: 0},
    {name: 'cherries', quantity: 5}
];

function isCherries (fruit) {
    return fruit.name === 'cherries';
}

void (JSON.stringify (inventory.find (isCherries)) === '{"name":"cherries","quantity":5}');

if (arrow_is_available) {
  void (eval ("inventory.find (fruit => fruit.name === 'bananas')") === inventory[1]);
}

/* Test the callback function arguments */
var src_array = [4, 6, 8, 12];
var array_index = 0;

function isPrime (element, index, array) {
  void (array_index++ === index);
  void (array === src_array)
  void (element === array[index]);

  var start = 2;
  while (start <= Math.sqrt (element)) {
    if (element % start++ < 1) {
      return false;
    }
  }
  return element > 1;
}

void (src_array.find (isPrime) === undefined);

src_array = [4, 5, 8, 12];
array_index = 0;
void (src_array.find (isPrime) === 5);


// Checking behavior when unable to get length
var obj = {};
Object.defineProperty (obj, 'length', { 'get' : function () { throw new ReferenceError ("foo"); } });
obj.find = Array.prototype.find;

try {
  obj.find ();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

var data = { 0: 1, 2: -3, 3: "string" }
void (Array.prototype.find.call (data, function (e) { return e < 5; }) === undefined);

// Checking behavior when unable to get element
var obj = {}
obj.length = 1;
Object.defineProperty (obj, '0', { 'get' : function () { throw new ReferenceError ("foo"); } });
obj.find = Array.prototype.find

try {
  obj.find (function () { return undefined; });
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when the first argument is not a callback
var array = [1, 2, 3];

try {
  array.find (5);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Checking behavior when the first argument does not exist
try {
  array.find ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Checking behavior when the there are more than 2 arguments
void (array.find (function (e) { return e < 2 }, {}, 8, 4, 5, 6, 6) === 1);

function func (element) {
  return element > 8;
}

/* ES v6.0 22.1.3.8.8.c
   Checking behavior when the first element deletes the second */
function f() { delete arr[1]; };
var arr = [0, 1, 2, 3];
Object.defineProperty(arr, '0', { 'get' : f });
Array.prototype.find.call(arr, func);

/* ES v6.0 22.1.3.8.8
   Checking whether predicate is called also for empty elements */
var count = 0;

[,,,].find(function() { count++; return false; });
void (count == 3);
