var str = new Map();
var iterator = str[ Symbol.iterator ]();

try {
  iterator.next.call({ })
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
