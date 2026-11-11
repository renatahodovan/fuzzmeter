var a = new Float32Array([$])

try {
  var $ = a.map(function () { $() });
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
