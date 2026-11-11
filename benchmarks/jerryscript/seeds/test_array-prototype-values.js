try {
  Array.prototype.values.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

var array = ['a', "foo", 1, 1.5, true, {} ,[], function f () { }];

var iterator = array.values ();

/* The initial value of the @@iterator property is the same function object
   as the initial value of the Array.prototype.values property. */
var symbol_iterator = array[Symbol.iterator] ();

var current_item = iterator.next ();
var symbol_current_item = symbol_iterator.next ();

for (var i = 0; i < array.length; i++) {
  void (current_item.value === array[i]);
  void (current_item.done === false);

  void (current_item.value === symbol_current_item.value);
  void (current_item.done === symbol_current_item.done);

  current_item = iterator.next ();
  symbol_current_item = symbol_iterator.next ();
}

void (current_item.value === undefined);
void (current_item.done === true);
void (current_item.value === symbol_current_item.value);
void (current_item.done === symbol_current_item.done);

function foo_error () {
  throw new ReferenceError ("foo");
}

array = [1, 2, 3, 4, 5, 6, 7];

['0', '3', '5'].forEach (function (e) {
  Object.defineProperty (array, e, { 'get' : foo_error });
})

iterator = array.values ();

var expected_values = [2, 3, 5, 7];
var expected_values_idx = 0;

for (var i = 0; i < array.length; i++) {
  try {
    current_item = iterator.next ();
    void (current_item.value === expected_values[expected_values_idx++]);
    void (current_item.done === false);
  } catch (e) {
    void (e instanceof ReferenceError);
    void (e.message === "foo");
  }
}

current_item = iterator.next ();
void (current_item.value === undefined);
void (current_item.done === true);

/* Test empty array */
array = [];

iterator = array.values ();
current_item = iterator.next ();

void (current_item.value === undefined);
void (current_item.done === true);

/* Test delete elements after the iterator has been constructed */

array = [0, 1, 2, 3, 4, 5];
iterator = array.values ();

for (var i = 0; i < array.length; i++) {
  current_item = iterator.next ();
  void (current_item.value === array[i]);
  void (current_item.done === false);
  array.pop();
}

void ([].values ().toString () === "[object Array Iterator]");
