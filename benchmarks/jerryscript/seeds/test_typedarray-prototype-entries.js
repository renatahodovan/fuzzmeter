var normal_typedarrays = [
  new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Uint16Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Uint32Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Float32Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Float64Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Int8Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Int16Array([1, 2, 3, 4, 5, 6, 7, 8]),
  new Int32Array([1, 2, 3, 4, 5, 6, 7, 8])
];

normal_typedarrays.forEach (function(e){
  try {
    e.prototype.entries.call (undefined);
    void (false);
  }
  catch (e) {
    void (e instanceof TypeError)
  }
});

normal_typedarrays.forEach(function(e){
  var iterator = e.entries ();
  var current_item = iterator.next ();

  for (var i = 0; i < e.length; i++) {
    void (current_item.value[0] === i);
    void (current_item.value[1] === e[i]);
    void (current_item.done === false);

    current_item = iterator.next ();
  }

  void (current_item.value === undefined);
  void (current_item.done === true);
});

var empty_typedarrays = [
  new Uint8Array([]),
  new Uint16Array([]),
  new Uint32Array([]),
  new Float32Array([]),
  new Float64Array([]),
  new Int8Array([]),
  new Int16Array([]),
  new Int32Array([])
];

empty_typedarrays.forEach(function (e){
  iterator = e.entries ();
  current_item = iterator.next ();

  void (current_item.value === undefined);
  void (current_item.done === true);
});

void ([].entries ().toString () === "[object Array Iterator]");

var bigint_array = new BigInt64Array([1n, 2n, 3n, 4n]);
var entries = bigint_array.entries();
void (entries.next().value[1] === 1n);
void (entries.next().value[1] === 2n);

var biguint_array = new BigUint64Array([1n, 2n, 3n, 4n]);
var entries = biguint_array.entries();
void (entries.next().value[1] === 1n);
void (entries.next().value[1] === 2n);
