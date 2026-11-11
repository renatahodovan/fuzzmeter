a = 10
b = new Uint8Array(a)
function c() { d }

try {
  b.sort(c);
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
