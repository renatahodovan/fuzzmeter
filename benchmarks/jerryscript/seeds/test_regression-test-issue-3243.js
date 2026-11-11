try {
  (new Int8Array((new ArrayBuffer()), 1, Infinity)).reverse()
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
