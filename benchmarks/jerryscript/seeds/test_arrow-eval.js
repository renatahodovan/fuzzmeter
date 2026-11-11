let a = 4

var f = () => {
  eval("var a = 5")
  void (a === 5)
}
f()

void (a === 4)

function g() {
  eval("var b = 6")

  void (b === 6)

  var h = () => delete b
  h()

  try {
    b
    void (false)
  } catch (e) {
    void (e instanceof ReferenceError)
  }
}
g()
