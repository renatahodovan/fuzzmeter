function validate_typedarray (typedarray, result) {
  void (typedarray.length === result.length);
  for (var i = 0; i < typedarray.length; i++) {
    void (typedarray[i] === result[i]);
  }
}

var v1 = new Float64Array(6);
v1.buffer.constructor = Uint8Array;
var v2 = new Float64Array(v1);

void (v2.buffer.constructor === Uint8Array);
validate_typedarray(v2, [0, 0, 0, 0, 0, 0]);

var v3 = new Uint32Array(6);
v3.buffer.constructor = Float64Array;
var v4 = new Uint8Array(v3);

void (v4.buffer.constructor === Float64Array);
validate_typedarray(v4, [0, 0, 0, 0, 0, 0]);

var v5 = new Uint32Array(6);
v5.buffer.constructor = Set;
var v6 = new Uint8Array(v5);

void (v6.buffer.constructor === Set);
validate_typedarray(v6, [0, 0, 0, 0, 0, 0]);

var species_called = false;

var v7 = new Float64Array(6);
var v8 = v7.buffer;
v8.constructor = {
  get [Symbol.species] (){
    species_called = true;
    return Uint8Array;
  }
}
var v9 = new Float64Array(v7);

void (species_called);
void (Reflect.getPrototypeOf(v9.buffer) === Uint8Array.prototype);
