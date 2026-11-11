var float_array = new Float32Array([1.125, 5.5, -1.25, -0.0]);
var int_array = new Int8Array([3, 2, 1, 100, -30])
var uint_array = new Uint8Array([3, 2, 1, 100, -30])
var empty_array = new Uint32Array();

void (float_array.toString() === "1.125,5.5,-1.25,0");
void (int_array.toString() === "3,2,1,100,-30");
void (uint_array.toString() === "3,2,1,100,226");
void (empty_array.toString() === "");
