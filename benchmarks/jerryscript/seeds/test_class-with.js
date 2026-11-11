var called = false
var obj = { f() { void (this === obj); called = true } }

function f() {
  void (false)
}

with (obj) {
  new class {
    constructor() {
      f()
    }
  }
}

void (called)
