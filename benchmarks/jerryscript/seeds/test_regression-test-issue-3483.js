function assertThrows(src) {
  try {
    eval(src);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

assertThrows('Setting `o.bar` to');
assertThrows('Setting `o.bar`; Setting `o.bar` to');
assertThrows('Setting `o.bar`; Setting `o.bar`; Setting `o.bar` to');
