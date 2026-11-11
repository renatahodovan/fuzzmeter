try {
  Array.prototype.entries.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

var array = ['a', "foo", 1, 1.5, true, {} ,[], function f () { }];

var iterator = array.entries ();

var current_item = iterator.next ();

for (var i = 0; i < array.length; i++) {
  void (current_item.value[0] === i);
  void (current_item.value[1] === array[i]);
  void (current_item.done === false);

  current_item = iterator.next ();
}

void (current_item.value === undefined);
void (current_item.done === true);

function foo_error () {
  throw new ReferenceError ("foo");
}

array = [1, 2, 3, 4, 5, 6, 7];

['0', '3', '5'].forEach (function (e) {
  Object.defineProperty (array, e, { 'get' : foo_error });
})

iterator = array.entries ();

var expected_values = [2, 3, 5, 7];
var expected_indices = [1, 2, 4, 6];
var expected_values_idx = 0;

for (var i = 0; i < array.length; i++) {
  try {
    current_item = iterator.next ();
    void (current_item.value[0] === expected_indices[expected_values_idx]);
    void (current_item.value[1] === expected_values[expected_values_idx]);
    void (current_item.done === false);
    expected_values_idx++;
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

iterator = array.entries ();
current_item = iterator.next ();

void (current_item.value === undefined);
void (current_item.done === true);

/* Test delete elements after the iterator has been constructed */

array = [0, 1, 2, 3, 4, 5];
iterator = array.entries ();

for (var i = 0; i < array.length; i++) {
  current_item = iterator.next ();
  void (current_item.value[0] === i);
  void (current_item.value[1] === array[i]);
  void (current_item.done === false);
  array.pop();
}

void ([].entries ().toString () === "[object Array Iterator]");
