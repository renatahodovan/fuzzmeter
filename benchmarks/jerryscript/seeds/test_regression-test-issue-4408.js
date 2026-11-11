try {
  eval('/(?<=^abc)def/');
} catch(e) {
  void (e instanceof SyntaxError);
}

try {
  eval('/(?a)/;')
} catch(e) {
  void (e instanceof SyntaxError);
}
