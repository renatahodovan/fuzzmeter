var normal_typedarrays = [
  new Uint8Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint16Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint32Array([0, 1, 2, 3, 0, 5, 6]),
  new Float32Array([0, 1, 2, 3, 0, 5, 6]),
  new Float64Array([0, 1, 2, 3, 0, 5, 6]),
  new Int8Array([0, 1, 2, 3, 0, 5, 6]),
  new Int16Array([0, 1, 2, 3, 0, 5, 6]),
  new Int32Array([0, 1, 2, 3, 0, 5, 6])
];

normal_typedarrays.forEach(function(e){

  try{
    e.prototype.indexOf.call (undefined);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  var index = e.indexOf(0);
  void (index === 0);
  void (e[index] === 0);

  // Regular input
  void (e.indexOf(0, 1) === 4);
  void (e.indexOf(0, 5) === -1);
  void (e.indexOf(3, -2) === -1);
  void (e.indexOf(5, -6) === 5);
  void (e.indexOf(2, -2) === -1);

  // Empty input
  void (e.indexOf() === -1);

  // String input
  void (e.indexOf("foo") === -1);
  void (e.indexOf(3, "foo") === 3);

  // Nan, +/-Infinity
  void (e.indexOf(0, NaN) === 0);
  void (e.indexOf(0, Infinity) === -1);
  void (e.indexOf(3, -Infinity) === 3);

  // Checking behavior when fromIndex is undefined
  e.set([1, 2]);

  void (e.indexOf(2, undefined) === 1);
  void (e.indexOf(2) === 1);

  // Checking behavior when start index >= length
  e.set([11, 22, 33, 44]);

  void (e.indexOf(44, 5) === -1);

  var fromIndex = {
    toString: function () {
      return {};
    },

    valueOf: function () {
      return {};
    }
  };

  e.set([0, 1]);

  try {
    e.indexOf(1, fromIndex);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

// Checking behavior when length is zero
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

empty_typedarrays.forEach(function(e){
  void (e.indexOf(0) === -1);
});
