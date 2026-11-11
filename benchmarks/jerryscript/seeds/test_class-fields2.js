var count = 0
class C1 {
  error = void (++count === 1)
  error = function() { throw 40.5 }()
}

try {
  new C1
  void (false)
} catch(e) {
  void (e === 40.5)
  void (count === 1)
}

count = 0
class C2 {
  constructor(a = void (++count === 1)) {}
  error = function() { throw "Err" }()
  error = void (false)
}

try {
  new C2
  void (false)
} catch(e) {
  void (e === "Err")
  void (count === 1)
}

count = 0
var o = {}

class C3 extends class {
  error = function() { throw o }()
} {
  constructor() {
    void (++count === 1)
    super()
    void (false)
  }
}

try {
  new C3
  void (false)
} catch (e) {
  void (e === o)
  void (count === 1)
}

count = 0
class C4 {
  constructor() {
    void (++count === 2)
  }
  a = void (++count === 1)
}

class C5 extends C4 {
  ok = void (++count === 3)
  error = function() { void (++count === 4); throw "Except" }()
  never = void (false)
}

try {
  new C5
  void (false)
} catch (e) {
  void (e === "Except")
  void (count === 4)
}

count = 0
o = []
class C6 {
  a = void (++count === 2)
}

class C7 extends C6 {
  constructor() {
    void (++count === 1)
    eval('super()')
    void (false)
  }
  ok = void (++count === 3)
  error = function() { void (++count === 4); throw o }()
  never = void (false)
}

try {
  new C7
  void (false)
} catch (e) {
  void (e === o)
  void (count === 4)
}

var res
class C8 {
  /* Create a non-configurable accessor */
  a = (res = this, Object.defineProperty(this, "b", { get() {} }));
  b = 6
}

try {
  new C8
  void (false)
} catch(e) {
  void (e instanceof TypeError)
  void (Reflect.ownKeys(res).toString() === "b,a")
}

class C9 {
  ["p" + 1]
  ["p" + 2] = (res = this, Object.freeze(this));
  p3
}

try {
  new C9
  void (false)
} catch(e) {
  void (e instanceof TypeError)
  void (Reflect.ownKeys(res).toString() === "p1")
}
