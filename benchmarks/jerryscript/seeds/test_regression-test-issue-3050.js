var counter = 0;
var expected = [0];

var b = [$];
function dConstr () { }
dConstr.prototype = b;
var d = new dConstr()
for (var $ in d) {
  counter++;
  void ($ in expected);
}

void (counter === 1);
