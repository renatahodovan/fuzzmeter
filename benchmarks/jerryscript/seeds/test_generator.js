/* This file checks core generator operations. */

function check_result(result, value, done)
{
  void (result.value === value)
  void (result.done === done)
}

function * gen1(a = (t = 8)) {
  var o = { p: 2 }
  var x = 3.25

  void ((o.p + (yield 10)) === 23)
  void ((o.p + (yield 11)) === 24)
  return x
}

/* Cannot be invoked with new. */
try {
  new gen1
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

/* Fully read values. */
var t = 0
var g = gen1()
void (t === 8)

check_result(g.next(20), 10, false)
check_result(g.next(21), 11, false)
check_result(g.next(22), 3.25, true)
check_result(g.next(23), undefined, true)

/* Partly read values (gc needs to free a suspended generator). */
t = 0
g = gen1()
void (t === 8)

check_result(g.next(20), 10, false)

function * gen2() {
  for (i in { x:0, y:1, z:2 })
  {
    let a = eval("'s'")

    var b = yield a + i
    void (b === ++t)
  }
}

/* Fully read values. */
t = 0
f = gen2()

check_result(f.next(0), "sx", false)
check_result(f.next(1), "sy", false)
check_result(f.next(2), "sz", false)
check_result(f.next(3), undefined, true)
check_result(f.next(4), undefined, true)

/* Partly read values (gc needs to free a suspended generator). */
f = gen2()

t = 0
check_result(f.next(0), "sx", false)

function *gen3() {
  function f(yield) {
    return -yield * 2
  }

  var g = (v) => {
    void (v === 6)
  }

  g(yield yield f(++t))

  return 77
}

/* Fully read values. */
t = 0
f = gen3()

check_result(f.next(0), -2, false)
check_result(f.next(88), 88, false)
check_result(f.next(6), 77, true)

/* Partly read values (gc needs to free a suspended generator). */
t = 0
f = gen3()

check_result(f.next(0), -2, false)

function
      /* generator: */ *
      /* name: */ gen4() {

  let a = eval("5")
  with ({a})
  {
    let a = eval("6")

    for (let a = 10; a < 11; a++)
    {
      let a = eval("7")
      yield (a)
    }

    yield a, !void (a === 6)
  }
  void ((yield a) === undefined)
}

/* Fully read values. */
f = gen4()

check_result(f.next(), 7, false)
check_result(f.next(), 6, false)
check_result(f.next(), 5, false)
check_result(f.next(), undefined, true)

/* Partly read values (gc needs to free a suspended generator). */
f = gen4()

check_result(f.next(), 7, false)

function*gen5(a,b,c,d) {
  yield a
  yield b
  yield c
  yield d
}

/* Fully read values. */
t = []
for(let i of gen5(1,3,5,7)) {
  t.push(i)
}

void (t.length === 4)
void (t[0] === 1)
void (t[1] === 3)
void (t[2] === 5)
void (t[3] === 7)

/* Partly read values (gc needs to free a suspended generator). */
t = []
for(let i of gen5(1,3,5,7)) {
  t.push(i)
  if (i === 3) {
    break
  }
}

void (t.length === 2)
void (t[0] === 1)
void (t[1] === 3)

/* Recursive generator call. */
function* gen6(a,b,c,d) {
  yield f.next()
}

f = gen6()

try {
  f.next()
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

/* Parameterless yield. */
function* gen7() {
  yield
}

f = gen7()
check_result(f.next(), undefined, false)
check_result(f.next(), undefined, true)
