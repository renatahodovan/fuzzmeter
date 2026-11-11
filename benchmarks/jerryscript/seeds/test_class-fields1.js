function check_syntax_error(code)
{
  try {
    eval(code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

function check_property(obj, name, value)
{
  property = Object.getOwnPropertyDescriptor(obj, name)
  void (typeof property === "object")
  void (property.value === value)
}

check_syntax_error("class C { get a = 5 }");
check_syntax_error("class C { id1 id2 }");
check_syntax_error("class C { a = 5,6 }");
check_syntax_error("class C { set\na = 6 }");
check_syntax_error("class C { constructor }");
check_syntax_error("class C { static constructor }");
check_syntax_error("class C { constructor = 1 }");
check_syntax_error("class C { static constructor = 1 }");
check_syntax_error("class C { f = arguments }");
check_syntax_error("class C { static f = a\\u0072guments }");
check_syntax_error("class C { f = () => arguments }");
check_syntax_error("class C { f = arguments => 1 }");
check_syntax_error("class C { f = ([arguments]) => 1 }");
check_syntax_error("new class { f = eval('arguments') }");
check_syntax_error("new class { f = eval('arguments => 1') }");

var res = 10
var counter = 0

function f1() {
  counter++
  return 5
}

var C1 = class {
  get = "a" + f1()
  static; set; a = () => Math.cos(0)
  v\u0061r
  f\u006fr = () => this
  arguments = this
}

res = new C1
check_property(res, "get", "a5")
check_property(res, "static", undefined)
check_property(res, "set", undefined)
void (res.a() === 1)
check_property(res, "var", undefined)
void (res.for() === res)
void (res.arguments === res)

class C2 {
  constructor(a = this.x, b = this.y) {
    void (a === undefined)
    void (b === undefined)
    check_property(this, 'x', 11)
    check_property(this, 'y', "ab")
  }
  x = 5 + 6
  y = "a" + 'b'
}

res = new C2

class C3 {
  constructor() {
    void (this.x === 1)
    return { z:"zz" }
  }
  x = 1
}

class C4 extends C3 {
  constructor() {
    super()
    void (Object.getOwnPropertyDescriptor(this, "x") === undefined)
    check_property(this, "y", 2)
    check_property(this, "z", "zz")
  }
  y = 2
}
new C4

var o = {}
class C5 extends C3 {
  'pr op' = o
  3 = true
}
res = new C5
void (Object.getOwnPropertyDescriptor(res, "x") === undefined)
check_property(res, "pr op", o)
check_property(res, "3", true)
check_property(res, "z", "zz")

class C6 {
  a= () => this
  b= this
}

class C7 extends C6 {
  c= () => this
  d= this
}

count = 0
class C8 extends C7 {
  constructor() {
    count++
    super()
  }

  e= () => this
  f= this
}

var res = new C8
void (res.a() === res)
void (res.b === res)
void (res.c() === res)
void (res.d === res)
void (res.e() === res)
void (res.f === res)

count = 0
class C9 {
  a=void (++count === 5)
  a=void (++count === 6)
  a=void (++count === 7)
  a=void (++count === 8)
  static a=void (++count === 1)
  static a=void (++count === 2)
  static a=void (++count === 3)
  static a=void (++count === 4)
}

void (count === 4)
new C9
void (count === 8)

count = 0
class C10 {
  [(void (++count == 1), "aa")] = void (++count == 5);
  [(void (++count == 2), "bb")] = void (++count == 6);
  cc = void (++count == 7);
  [(void (++count == 3), "aa")] = void (++count == 8);
  [(void (++count == 4), "bb")] = void (++count == 9);
}

void (count == 4)
void (Reflect.ownKeys(new C10).toString() === "aa,bb,cc");
void (count == 9)

res = "p"
class C11 {
  p1 = void (Reflect.ownKeys(this).toString() === "");
  [res + 2] = void (Reflect.ownKeys(this).toString() === "p1");
  [res + 1] = void (Reflect.ownKeys(this).toString() === "p1,p2");
  p3 = void (Reflect.ownKeys(this).toString() === "p1,p2");
  [res + 4] = void (Reflect.ownKeys(this).toString() === "p1,p2,p3");
}
new C11
