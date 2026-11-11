try {
  new RegExp("\{{91406,456}");
  void (false);
} catch(e) {
  void (e instanceof SyntaxError)
}

try {
  new RegExp("\{91406,456}");
  void (false);
} catch(e) {
  void (e instanceof SyntaxError)
}

try {
  new RegExp("\({91406,456}");
  void (false);
} catch(e) {
  void (e instanceof SyntaxError)
}
