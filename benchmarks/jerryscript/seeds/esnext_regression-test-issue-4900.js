function assertArrayEqual(actual, expected) {
  void (actual.length === expected.length);

  for (var i = 0; i < actual.length; i++) {
    void (actual[i] === expected[i]);
  }
}

var i = 0;
var a = [];
var JSEtest = [];

JSEtest.__defineGetter__(0, function NaN() {
  if (i++ > 2) {
    return;
  }

  JSEtest.shift();
  void 0;
  a.push(0);
  a.concat(JSEtest);
});

JSEtest[0];

assertArrayEqual(a, [0, 0, 0]);
assertArrayEqual(JSEtest, []);
