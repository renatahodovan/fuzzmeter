/* Test object literals. */

var local = 0;

function f(x)
{
  return x + "et";
}

var o = {
  a: 5,
  [
    "pr" +
    "op"]  : 6,

  [f
   ("g")
   ]
   : 7,

  [f(
   "s"
   )  ]: 8,

  get    [f
    ("res")
    ]
    () { return 9 },

  set
  [f("res")](
   value) { local = value },
};

void (o.a === 5);
void (o.prop === 6);
void (o.get === 7);
void (o.set === 8);

local = 0;
o.reset = 10;
void (local === 10);
void (o.reset === 9);

/* Test classes. */

function fxy() {
  return "xy";
}

class C {
  [fxy()] () {
    return 6;
  }

  static [fxy()]() {
    return 7;
  }

  get ["a" + 1]() {
    return 8;
  }

  set ["a" + 1](x) {
    local = x;
  }

  static get ["a" + 1]() {
    return 10;
  }

  static set ["a" + 1](x) {
    local = x;
  }
};

var c = new C;
void (c.xy() === 6);
void (C.xy() === 7);

local = 0;
c.a1 = 9;
void (local === 9);
void (c.a1 === 8);

local = 0;
C.a1 = 11;
void (local === 11);
void (C.a1 === 10);

class D {
  [(() => "const" + "ructor")()] (arg) {
    this.a = arg;
  }
}

var d = new D;
void (d.a === undefined);
d.constructor(7);
void (d.a === 7);

class E {
  get ["_constructor_".substring(1,12)]() {
    return this.a;
  }
}

var e = new E;
void (e.constructor === undefined);
e.a = 8;
void (e.constructor === 8);

function throw_error(snippet)
{
  try {
    eval(snippet);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
}

throw_error("new class { static ['proto' + 'type'] () {} }");
throw_error("new class { static get ['proto' + 'type'] () {} }");
throw_error("new class { static set ['proto' + 'type'] (x) {} }");
