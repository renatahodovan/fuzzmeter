try {
  void (!({} instanceof assert));
} catch(e) {
  void (false);
}

try {
  ({} instanceof Math.sin);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

Math.sin.prototype = {}

try {
  void (!({} instanceof Math.sin));
} catch(e) {
  void (false);
}
