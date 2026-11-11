function f1(a)
{
  void (a === 2)
  {
    void (a() === 1)
    function a() { return 1 }
  }
  void (a === 2)
}
f1(2)

function f2([a])
{
  void (a === 4)
  {
    void (a() === 3)
    function a() { return 3 }
  }
  void (a === 4)
}
f2([4])

function f3(a)
{
  void (a() === 5)
  {
    void (a() === 6)
    function a() { return 6 }
  }
  void (a() === 5)

  function a() { return 5 }
}
f3(7)

function f4(a)
{
  void (a === 8)
  {
    eval("function a() { return 9 }")
    void (a() === 9)
  }
  void (a() === 9)
}
f4(8)

function f5(a, b = function() { return a }) {
  function a() { return 9 }

  void (a() === 9)
  void (b() === 10)
}
f5(10)
