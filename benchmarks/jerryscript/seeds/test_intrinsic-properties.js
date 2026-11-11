void (Array.prototype.values === Array.prototype[Symbol.iterator]);
void (Set.prototype.values === Set.prototype[Symbol.iterator]);
void (Set.prototype.keys === Set.prototype[Symbol.iterator]);
void (Map.prototype.entries === Map.prototype[Symbol.iterator]);
void (Date.prototype.toGMTString === Date.prototype.toUTCString);
void (Number.parseInt === parseInt);
void (Number.parseFloat === parseFloat);

var typedarrays = [Uint8Array, Uint16Array, Uint32Array, Int8Array, Int16Array, Int32Array, Float32Array, Float64Array];
for (ta1 of typedarrays) {
  for (ta2 of typedarrays) {
    void (ta1.prototype.values === ta2.prototype[Symbol.iterator]);
  }

  void (ta1.prototype.toString === Array.prototype.toString);
}
