var arr = [ , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , ];
arr [4294967294] = 0
void (arr.length === 4294967295);
void (arr[4294967294] === 0);

var arrb = new ArrayBuffer(13);

try {
  var d = new DataView(arrb, 12, -Infinity);
  d.setFloat32(1, 1);
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
