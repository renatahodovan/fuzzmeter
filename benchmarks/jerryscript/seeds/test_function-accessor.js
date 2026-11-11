var g = (Object.getOwnPropertyDescriptor({get a(){}}, 'a')).get;

try {
  new g;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var s = (Object.getOwnPropertyDescriptor({set a(value){}}, 'a')).set;

try {
  new s;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
