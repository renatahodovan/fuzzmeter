void (ArrayBuffer.isView() === false);
void (ArrayBuffer.isView([]) === false);
void (ArrayBuffer.isView({}) === false);
void (ArrayBuffer.isView(null) === false);
void (ArrayBuffer.isView(undefined) === false);
void (ArrayBuffer.isView(new ArrayBuffer(10)) === false);

void (ArrayBuffer.isView(new Int8Array()) === true);
void (ArrayBuffer.isView(new Uint8Array()) === true);
void (ArrayBuffer.isView(new Uint8ClampedArray()) === true);
void (ArrayBuffer.isView(new Int16Array()) === true);
void (ArrayBuffer.isView(new Uint16Array()) === true);
void (ArrayBuffer.isView(new Int32Array()) === true);
void (ArrayBuffer.isView(new Uint32Array()) === true);
void (ArrayBuffer.isView(new Float32Array()) === true);
void (ArrayBuffer.isView(new Float64Array()) === true);

void (ArrayBuffer.isView(new Int8Array(10).subarray(0, 3)) === true);

var buffer = new ArrayBuffer(2);
var dv = new DataView(buffer);
void (ArrayBuffer.isView(dv) === true);
