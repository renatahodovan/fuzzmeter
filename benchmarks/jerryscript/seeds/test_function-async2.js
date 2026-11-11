/* This test checks async modifiers (nothing else). */

function check_syntax_error (code)
{
  try {
    eval (code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

check_syntax_error("function async f() {}")
check_syntax_error("(a,b) async => 1")
/* SyntaxError because arrow declaration is an assignment expression. */
check_syntax_error("async * (a,b) => 1")
check_syntax_error("({ *async f() {} })")
check_syntax_error("class C { async static f() {} }")
check_syntax_error("class C { * async f() {} }")
check_syntax_error("class C { static * async f() {} }")


function check_promise(p, value)
{
  void (p instanceof Promise)

  p.then(function(v) {
    void (v === value)
  })
}

var o = {
  async f() { return 1 },
  async() { return 2 },
  async *x() {}, /* Parser test, async iterators are needed to work. */
}

check_promise(o.f(), 1)
void (o.async() === 2)

class C {
  async f() { return 3 }
  async *x() {} /* Parser test, async iterators are needed to work. */
  static async f() { return 4 }
  static async *y() {} /* Parser test, async iterators are needed to work. */
  async() { return 5 }
  static async() { return 6 }
}

var c = new C

check_promise(c.f(), 3)
check_promise(C.f(), 4)
void (c.async() === 5)
void (C.async() === 6)
