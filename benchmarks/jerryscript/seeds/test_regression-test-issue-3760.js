var split = RegExp.prototype[Symbol.split];

try {
  split.call({[Symbol.match]: "g"});
  void (false);
} catch (ex) {
  void (ex instanceof SyntaxError);
}
