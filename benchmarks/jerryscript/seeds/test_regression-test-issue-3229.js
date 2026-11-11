var NISLFuzzingFunc = function(e) {
  Number(0).toString(e);
};

var NISLParameter4 = "Hello Jerry";

try {
  NISLFuzzingFunc(NISLParameter4);
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
try {
  Number.prototype.toString.call(-Infinity, "Unicorn invasion");
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
