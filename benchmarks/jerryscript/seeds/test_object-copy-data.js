function checkOwnProperties(obj, propList)
{
  names = Object.getOwnPropertyNames(obj)
  void (names.length === propList.length)

  for (var i = 0; i < propList.length; ++i)
  {
    void (names[i] === propList[i])

    var descriptor = Object.getOwnPropertyDescriptor(obj, names[i])
    void (descriptor.writable == true && descriptor.get === undefined && descriptor.set === undefined);
  }
}

var o = {..."a" + "bc"}

void (o[0] === "a")
void (o[1] === "b")
void (o[2] === "c")
checkOwnProperties(o, ["0", "1", "2"])

s = { a:3.5, b() {}, get c() { return "Prop" } }
o = {...null, ...undefined, ...s}

void (o.a === 3.5)
void (o.b === s.b)
void (o.c === "Prop")
checkOwnProperties(o, ["a", "b", "c"])

s = { a:"X", b:-1.25, c:"Str" }
o = { get a() {}, set b(v) {}, ...s, c() { return 1 }}

void (o.a === "X")
void (o.b === -1.25)
void (o.c() === 1)
checkOwnProperties(o, ["a", "b", "c"])

s = { p1:[1,2], "(a)":"Msg" }
Object.defineProperty(s, 'nonEnumerable', { value: 8.75, writable: true, enumerable:false });
void (s.nonEnumerable === 8.75)

o = { ...s, "p!":5, ...s, ...s }
void (o.p1 === s.p1)
void (o["(a)"] === "Msg")
void (o["p!"] === 5)
checkOwnProperties(o, ["p1", "(a)", "p!"])

var sym = Symbol('Any')
s = [ { [sym]:5, a:6 } ]
o = { ...((s))[0] }

void (o[sym] === 5)
void (o.a === 6)
checkOwnProperties(o, ["a"])
