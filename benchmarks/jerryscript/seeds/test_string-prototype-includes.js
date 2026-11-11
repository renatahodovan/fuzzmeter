var x = "Good King Moggle Mog XII";
void (x.includes ("Moggle"));
void (x.includes ("Moggle Mog", 3));
void (x.includes (""));
void (x.includes ([]));

var y = "Nidhogg's Rage";
void (y.includes ("Dragon") === false);
void (y.includes ("Rage", 11) === false);
void (y.includes ("Final", "Fantasy") === false);
void (y.includes ("Hydaelyn", 30) === false);
void (y.includes (undefined) === false);

void (String.prototype.includes.call (5) === false);

var test_obj = {toString: function() { return "The world of Eorzea"; } };
test_obj.includes = String.prototype.includes;
void (test_obj.includes ("Eorzea") === true);
void (test_obj.includes ("Viera") === false);

try {
  String.prototype.includes.call (Symbol());
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.includes.call (undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype.includes.call (null);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var z = /[/]/;
try {
  y.includes (z);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

z[Symbol.match] = false;
void (y.includes(z) === false);

try {
  "foo".includes({[Symbol.match] : true});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".includes({get [Symbol.match] () { throw 5}});
  void (false);
} catch (e) {
  void (e === 5);
}
