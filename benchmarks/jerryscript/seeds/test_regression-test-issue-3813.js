var o = Object("str");
o.toString = function() { throw "toString error" };

try {
  JSON.stringify(o);
  void (false);
} catch (e) {
  void (e === "toString error");
}
