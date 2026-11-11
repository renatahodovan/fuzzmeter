/* Integer */
var normal_typedarrays = [
  new Int8Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint8Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint8ClampedArray([0, 1, 2, 3, 0, 5, 6]),
  new Int16Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint16Array([0, 1, 2, 3, 0, 5, 6]),
  new Int32Array([0, 1, 2, 3, 0, 5, 6]),
  new Uint32Array([0, 1, 2, 3, 0, 5, 6]),
];

/* Float */
var float_typedarrays = [
  new Float32Array([1.5, 1.5, 2.5, 3.5, 0.5, 5.5, 10.5]),
  new Float64Array([1.5, 2.5, 3.5, 0.5, 5.5, 6.5, 10.5]),
];

/* BigInt */
var bigint_typedarrays = [
  new BigInt64Array([3n, 10n, 2n, 3n, 4n, 5n, 6n]),
  new BigUint64Array([3n, 1n, 2n, 3n, 33n, 5n, 6n])
];

var index = normal_typedarrays[0].at(0);
void (index === 0);
void (normal_typedarrays[index].at(0) === 0);

/* Integer input */
normal_typedarrays.forEach(function(e){
  void (e.at(normal_typedarrays[1].length) === undefined);
  void (e.at(normal_typedarrays[2].length+1) === undefined);
  void (e.at(normal_typedarrays[3].length-1) === 6);
  void (e.at(0) === 0);
  void (e.at("-1") === 6);
  void (e.at(-1) === 6);
  void (e.at("-20") === undefined);
  void (e.at(100) === undefined)
});

/* Float input */
float_typedarrays.forEach(function(f){
  void (f.at(float_typedarrays[1].length) === undefined);
  void (f.at(0) === 1.5);
  void (f.at("-1") === 10.5);
  void (f.at(-1) === 10.5);
  void (f.at("-20") === undefined);
  void (f.at(100) === undefined)
});

/* BigInt input */
bigint_typedarrays.forEach(function(b){
  void (b.at(bigint_typedarrays[1].length) === undefined);
  void (b.at(0) === 3n);
  void (b.at("-1") === 6n);
  void (b.at(-1) === 6n);
  void (b.at("-20") === undefined);
  void (b.at(100) === undefined)
});

normal_typedarrays.forEach(function(e){
  try {
    e.prototype.at.call(undefined);
    void (false);
  } catch(e) {
    void (e instanceof TypeError);
  }
});
