var str = "123" + "test123";

try {
  str.repeat([1073741823]);
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
