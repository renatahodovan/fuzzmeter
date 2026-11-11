var ab = new Int8Array(20).map((v, i) => i + 1).buffer;
var ta = new Int8Array(ab, 0, 10);
ta.constructor = {
  [Symbol.species]: function (len) {
    return new Int8Array(ab, 1, len);
  }
};

var tb = ta.slice();

for (let e of ta) {
  void (e === 1);
}

for (let e of tb) {
  void (e === 1);
}
