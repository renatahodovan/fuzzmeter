try {
  Array.prototype.keys.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

var array = ['a', "foo", 1, 1.5, true, {} ,[], function f () { }];

var iterator = array.keys ();

var current_item = iterator.next ();

for (var i = 0; i < array.length; i++) {
  void (current_item.value === i);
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

iterator = array.keys ();

for (var i = 0; i < array.length; i++) {
  try {
    current_item = iterator.next ();
    void (current_item.value === i);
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

iterator = array.keys ();
current_item = iterator.next ();

void (current_item.value === undefined);
void (current_item.done === true);

/* Test delete elements after the iterator has been constructed */

array = [0, 1, 2, 3, 4, 5];
iterator = array.keys ();

for (var i = 0; i < array.length; i++) {
  current_item = iterator.next ();
  void (current_item.value === i);
  void (current_item.done === false);
  array.pop();
}

void ([].keys ().toString () === "[object Array Iterator]");
