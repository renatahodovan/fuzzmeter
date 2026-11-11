var sab = new SharedArrayBuffer(4);
var a = new Int32Array(sab);

/* TODO: replace with the correct value whenever AtomicModifyWrite is properly implemented */
void (Atomics.add(a, -0, 1) === 0);
