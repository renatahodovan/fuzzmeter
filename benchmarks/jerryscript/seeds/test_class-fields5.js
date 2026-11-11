var count = 0

class C1 {
  constructor() {
    void (++count === 3)
  }

  a = (void (++count === 2), 1.1)
}

class C2 extends C1 {
  constructor() {
    var s = () => super()

    function g() {
      void (++count === 1)
      eval("s()");
    }

    g();
    void (++count === 5)
  }

  b = (void (++count === 4), "prop")
}

var c = new C2
void (count === 5)
void (c.a === 1.1)
void (c.b === "prop")

var o = {}
count = 0

class C3 extends C1 {
  constructor() {
    var s = () => () => eval("() => eval('super()')")

    function g() {
      void (++count === 1)
      s()()()
    }

    g();
    void (++count === 5)
  }

  b = (void (++count === 4), o)
}

c = new C3
void (count === 5)
void (c.a === 1.1)
void (c.b === o)

var f
class C4 extends Array {
  a = 6.6

  constructor() {
    f = () => super()
    super()
  }
}
c = new C4
void (c.a === 6.6)

try {
  f()
  void (false)
} catch(e) {
  void (e instanceof ReferenceError)
}
