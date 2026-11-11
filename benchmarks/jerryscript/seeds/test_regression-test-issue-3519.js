try {
  eval('function method () { [""] = $ }');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);  
}

try {
  eval ("function mm () { [new.target] = 3; }");
  void (false);
} catch (ex) {
  void (ex instanceof SyntaxError);
}
