switch (1) {
default:
  var o = {
    value: 10,
    func() {
      return 234 + this.value;
    },
    ["a" + "b"]() {
      return 456 - this.value;
    }
  }
}

void (o.func() === 244);
void (o.ab() === 446);

switch (1) {
default:
  var ab = 5;
  var cd = 6;
  o = {
    ab,
    cd: 8,
    cd
  }
}

void (o.ab === 5);
void (o.cd === 6);

function exception_expected(str) {
  try {
    eval(str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

// These forms are invalid.
exception_expected('({ true })');
exception_expected('({ 13 })');
exception_expected('({ "x" })');

switch (1) {
default:
  // These forms are valid.
  ({ true: true });
  ({ 13: 13 });
  ({ "x": "x" });

  var get = 8;
  var set = 12;
  var o = ({ get, set });

  void (o.get == 8);
  void (o.set == 12);
}

var obj = { get() { return 5; }, set() { return 6; } };

void (obj.get() === 5);
void (obj.set() === 6);
