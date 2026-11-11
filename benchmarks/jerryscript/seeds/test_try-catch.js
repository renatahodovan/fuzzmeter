var e = -1

function f1()
{
  void (e === undefined)
  try {
    throw 0
  } catch (e) {
    var e = 1
    void (e === 1)
  }
  void (e === undefined)
}
f1()

function f2()
{
  void (e === undefined)
  try {
    throw 0
  } catch (e) {
    {
      var e = 2
      void (e === 2)
    }
    void (e === 2)
  }
  void (e === undefined)
}
f2()

function f3()
{
  void (e === -1)
  try {
    throw [0]
  } catch ([e]) {
    {
      try {
        eval("var e = 2")
        void (false)
      } catch (e) {
        void (e instanceof SyntaxError)
      }
    }
    void (e === 0)
  }
  void (e === -1)
}
f3()

function f4()
{
  void (e === undefined)
  try {
    throw 0
  } catch (e) {
    {
      function e() { return 3 }
      void (e() === 3)
    }
    void (e === 0)
  }
  void (e() === 3)
}
f4()

function f5()
{
  void (e === -1)
  try {
    throw 0
  } catch (e) {
    {
      eval("function e() { return 3 } void(e === 0)")
      void (e === 0)
    }
    void (e === 0)
  }
  void (e() === 3)
}
f5()

function f6()
{
  let e = 4;
  void (e === 4)
  try {
    throw 0
  } catch (e) {
    {
      function e() { return 5 }
      void (e() === 5)
    }
    void (e === 0)
  }
  void (e === 4)
}
f6()

function f7()
{
  let e = 6;
  void (e === 6)
  try {
    throw 0
  } catch (e) {
    {
      eval("function e() { return 7 } void(e() === 7)")
    }
    void (e === 0)
  }
  void (e === 6)
}
f7()

function f8()
{
  var cnt = 0;

  try {
    throw "A"
    asert(false)
  } catch {
    cnt++
  }

  let i = 0
  const j = 0

  try {
    throw {}
    asert(false)
  } catch {
    const i = 1.5
    let j = 2
    cnt += i * j
  }

  void (i === 0)
  void (j === 0)
  return cnt
}

try {
  void (f8() === 4)
} catch {
  void (false)
}
