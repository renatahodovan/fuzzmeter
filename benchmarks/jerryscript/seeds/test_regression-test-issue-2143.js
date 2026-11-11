var a = new Uint8Array(2);

try {
  a[0] = { valueOf : function() { throw "intoint"; } };
  void (false);
} catch (e) {
  void (e === "intoint")
}
