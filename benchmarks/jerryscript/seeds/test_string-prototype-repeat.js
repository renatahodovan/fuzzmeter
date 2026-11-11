// ES v6.0 21.1.3.13.6
var z = "I am vengeance";
try {
  z.repeat (-1);
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}

// ES v6.0 21.1.3.13.7
var x = "I am the night";
try {
  void (z.repeat (Infinity));
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}

// ES v6.0 21.1.3.13.8
void (z.repeat (0) === "");
void (z.repeat (NaN) === "");

var y = "I am batman ";
void (y.repeat (3) === "I am batman I am batman I am batman ");

void (String.prototype.repeat.call ("My cat is awesome. ", 3) === "My cat is awesome. My cat is awesome. My cat is awesome. ");

try {
  String.prototype.repeat.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.repeat.call (null);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.repeat.call (undefined, "Sylveon");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var a = Symbol ("Unicorn invasion.", 3);
try {
  String.prototype.repeat.call (a);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
