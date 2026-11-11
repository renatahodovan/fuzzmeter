try {
  (function () {
    var d = new DataView(new ArrayBuffer())
    for (var $; ;) {
      d.setInt8(0)
    }
  })()
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
