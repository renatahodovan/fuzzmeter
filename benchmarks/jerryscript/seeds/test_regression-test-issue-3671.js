var obj = {
  get source() {
      return "Iam"
  },
  [Symbol.match]: true
}

var regexp = new RegExp(obj);
void (regexp.source === "Iam");

Object.defineProperty(obj, 'flags', {'get' : function () {throw 42}});

try {
  new RegExp(obj);
  void (false);
} catch (e) {
  void (e === 42);
}
