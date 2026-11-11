function check_syntax_error (code)
{
  try {
    eval (code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

check_syntax_error ("'use strict'; if (true) function f() {}")
check_syntax_error ("'use strict'; if (true) ; else function f() {}")
check_syntax_error ("'use strict'; a: function f() {}")
check_syntax_error ("if (true) async function f() {}")
check_syntax_error ("if (true) ; else async function f() {}")
check_syntax_error ("if (true) a: function f() {}")
check_syntax_error ("if (true) ; else a: function f() {}")

var g = 1
var h = 1

function f1(p)
{
  void (g === undefined)
  void (h === undefined)

  if (p)
    // Same as: { function g() { return 3 } }
    function g() { return 3 }
  else
    // Same as: { function h() { return 4 } }
    function h() { return 4 }

  if (p) {
    void (g() === 3)
    void (h === undefined)
  } else {
    void (g === undefined)
    void (h() === 4)
  }
}

f1(true)
f1(false)

function f2()
{
  void (g() === 2)
  a: b: c: d: function g() { return 2 }

  void (h === undefined)

  {
    void (h() === 3)
    a: b: c: d: function h() { return 3 }
  }

  void (h() === 3)

  try {
    void (h() === 4)
    a: b: c: d: function h() { return 4 }
    throw 1
  } catch (e) {
    void (h() === 5)
    a: b: c: d: function h() { return 5 }
  } finally {
    void (h() === 6)
    a: b: c: d: function h() { return 6 }
  }

  void (h() === 6)

  switch (1) {
  default:
    void (h() === 7)
    a: b: c: d: function h() { return 7 }
  }

  void (h() === 7)
}
f2()

function f3()
{
  void (h === undefined)

  {
    let a = eval("1")
    void (a === 1)
    void (h() === 1)
    a: b: c: d: function h() { return 1 }
  }

  void (h() === 1)

  {
    eval("a: b: c: d: function h() { return 2 }")
    void (h() === 2)
  }

  void (h() === 2)
}
f3()
