var x = "My cat is awesome";
void (x.startsWith ("My"));
void (x.startsWith ("cat", 3));
void (x.startsWith ("awesome", 10));
void (x.startsWith (""));
void (x.startsWith ("", 1));
void (x.startsWith ("", 17));
void (x.startsWith ([]));

void (x.startsWith ("doggo") === false);
void (x.startsWith ("awesome", 2) === false);
void (x.startsWith ("awesome", "oi") === false);
void (x.startsWith ("kitten", 30) === false);
void (x.startsWith (undefined) === false);
void (String.prototype.startsWith.call (5) === false);

var test_obj = {toString: function() { return "The world of Eorzea"; } };
test_obj.startsWith = String.prototype.startsWith;
void (test_obj.startsWith ("The") === true);
void (test_obj.startsWith ("Viera") === false);

try {
  String.prototype.startsWith.call (Symbol());
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.startsWith.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

y = /[/]/;
try {
  x.startsWith (y);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

y[Symbol.match] = false;
void (x.startsWith(y) === false);

try {
  "foo".startsWith({[Symbol.match] : true});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".startsWith({get [Symbol.match] () { throw 5}});
  void (false);
} catch (e) {
  void (e === 5);
}
