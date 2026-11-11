try {
  Object (...1, {});
  void (false);
} catch (ex) {
  // expected error: "TypeError: object is not iterable"
  void (ex instanceof TypeError);
}

try {
  Object (...1, {}, {});
  void (false);
} catch (ex) {
  // expected error: "TypeError: object is not iterable"
  void (ex instanceof TypeError);
}

try {
  Object (...1, { "prop": 2 }, 1, { "prop": 2 });
  void (false);
} catch (ex) {
  // expected error: "TypeError: object is not iterable"
  void (ex instanceof TypeError);
}

try {
  Object (...1, "str");
  void (false);
} catch (ex) {
  // expected error: "TypeError: object is not iterable"
  void (ex instanceof TypeError);
}

try {
  Object (...[], { "prop": 2 }, 1, { "prop": 2 }, ...1);
  void (false);
} catch (ex) {
  // expected error: "TypeError: object is not iterable"
  void (ex instanceof TypeError);
}
