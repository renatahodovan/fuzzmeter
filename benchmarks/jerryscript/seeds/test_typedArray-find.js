var arrow_is_available = false;

try {
  void (eval ("(f => 5) ()") === 5);
  arrow_is_available = true;
} catch (e) {
  void (e instanceof SyntaxError);
}

var typedArrayTypes = [Int8Array,
                       Uint8Array,
                       Uint8ClampedArray,
                       Int16Array,
                       Uint16Array,
                       Int32Array,
                       Uint32Array,
                       Float32Array,
                       Float64Array];


typedArrayTypes.forEach (function (TypedArray) {

  var array1 = new TypedArray ([5, 12, 0, 8, 120, 44]);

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

  if (arrow_is_available) {
      void (eval ("array1.find (e => e > 100)") === 120);
  }

  /* Test the callback function arguments */
  var src_array = new TypedArray ([4, 6, 8, 12]);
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

  src_array = new TypedArray ([4, 5, 8, 12]);
  array_index = 0;
  void (src_array.find (isPrime) === 5);

  // Checking behavior when the given object is not %TypedArray%
  try {
    TypedArray.prototype.find.call (5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  // Checking behavior when the first argument is not a callback
  var array = new TypedArray ([1, 2, 3]);

  try {
    array.find (5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  // Checking behavior when the first argument is not exists
  try {
    array.find ();
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  // Checking behavior when the there are more than 2 arguments
  void (array.find (function (e) { return e < 2 }, {}, 8, 4, 5, 6, 6) === 1);
})
