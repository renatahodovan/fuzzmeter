var x = "Dancer of the Boreal Valley";
void (x.endsWith ("Valley"));
void (x.endsWith ("Boreal", 20));
void (x.endsWith ("Dancer", 6));
void (x.endsWith (""));
void (x.endsWith ([]));

var y = "Lalafell";
void (y.endsWith ("Lala") === false);
void (y.endsWith ("fell", 2) === false);
void (y.endsWith ("Final", "Fantasy") === false);
void (y.endsWith ("Hydaelyn", 30) === false);
void (y.endsWith (undefined) === false);

void (String.prototype.endsWith.call (5) === false);

var test_obj = {toString: function() { return "A realm reborn"; } };
test_obj.endsWith = String.prototype.endsWith;
void (test_obj.endsWith ("reborn") === true);
void (test_obj.endsWith ("realm") === false);

try {
  String.prototype.endsWith.call (Symbol());
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.endsWith.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.endsWith.call (null);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var z = /[/]/;
try {
  y.endsWith (z);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

z[Symbol.match] = false;
void (y.endsWith(z) === false);

try {
  "foo".endsWith({[Symbol.match] : true});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".endsWith({get [Symbol.match] () { throw 5}});
  void (false);
} catch (e) {
  void (e === 5);
}
