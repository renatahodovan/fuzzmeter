try {
  {
    A;
    class A { }
  }
  void (false)
} catch (e) {
  void (e instanceof ReferenceError)
}

try {
  {
    class A { [A] () {} }
  }
  void (false)
} catch (e) {
  void (e instanceof ReferenceError)
}

try {
  {
    var a = class A { [A] () {} }
  }
  void (false)
} catch (e) {
  void (e instanceof ReferenceError)
}

{
  class C {
    a = C
    static b = C
  }

  var X = C
  C = 6
  var c = new X

  void (X.b === X)
  void (c.a === X)
}

{
  let a = 6
  let b = 7
  class C {
    p = a + b
  }
  void ((new C).p === 13)
}

try {
  {
    class C { static a = C = 5  }
  }
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

try {
  {
    class C { static [C = 5] = 6 }
  }
  void (false)
} catch (e) {
  void (e instanceof ReferenceError)
}
