try {
  eval('[this,000000000,this,99999999=9999999]');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  eval('[this,999+=8]');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
