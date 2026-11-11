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
    e.prototype.keys.call (undefined);
    void (false);
  }
  catch (e) {
    void (e instanceof TypeError)
  }
});

normal_typedarrays.forEach(function (e){
  var iterator = e.keys ();
  var current_item = iterator.next ();

  for (var i = 0; i < e.length; i++) {
    void (current_item.value === i);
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
  iterator = e.keys ();
  current_item = iterator.next ();

  void (current_item.value === undefined);
  void (current_item.done === true);
});

void ([].keys ().toString () === "[object Array Iterator]");
