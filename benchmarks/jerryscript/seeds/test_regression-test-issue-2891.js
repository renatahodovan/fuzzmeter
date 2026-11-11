function f (name){
  delete this.keywords[name];
  void (false);
}

try {
  f ("jerry");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
