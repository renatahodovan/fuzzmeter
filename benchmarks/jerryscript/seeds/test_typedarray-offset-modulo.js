var types = [
  Uint16Array,
  Uint32Array,
  Float32Array,
  Float64Array,
  Int16Array,
  Int32Array,
]

var buffer = new ArrayBuffer (100);

for (var idx = 0; idx < types.length; idx++) {
  try {
    var target = types[idx];

    /* TypedArray should throw error on incorrect offset (offset % elementSize != 0)! */
    new target (buffer, target.BYTES_PER_ELEMENT + 1, 1);
    void (false);
  } catch (ex) {
    void (ex instanceof RangeError);
  }
}
