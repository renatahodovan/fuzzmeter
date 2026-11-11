try {
  eval(`var errorMessage = "toStringThrows"

  var toStringThrows = {
    "foo//bar/baz//foo"
  }

  try {
    var obj = {};
    obj[toStringThrows] = 3;
    assert(false);
  } catch (e) {
    assert(e.message == errorMessage);
  }
  `);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
