function check_result(result, value, done)
{
  void (result.value === value)
  void (result.done === done)
}

function *gen1() {
  yield 1
  yield *[2,3,4]
  yield 5
}

var g = gen1()
check_result(g.next(), 1, false)
check_result(g.next(), 2, false)
check_result(g.next(), 3, false)
check_result(g.next(), 4, false)
check_result(g.next(), 5, false)
check_result(g.next(), undefined, true)

function *gen2() {
  yield * true
}

try {
  g = gen2()
  g.next()
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

var t0 = 0, t1 = 0

function *gen3() {
  function *f() {
    try {
      yield 5
    } finally {
      t0 = 1
    }
  }

  try {
    yield *f()
  } finally {
    t1 = 1
  }
}

g = gen3()
check_result(g.next(), 5, false)
check_result(g.return(13), 13, true)
void (t0 === 1)
void (t1 === 1)

t0 = -1
t1 = 0

function *gen4() {
  function next(arg)
  {
    t0++;

    if (t0 === 0)
    {
      void (arg === undefined);
      return { value:2, done:false }
    }
    if (t0 === 1)
    {
      void (arg === -3);
      return { value:3, done:false }
    }
    void (arg === -4);
    return { value:4, done:true }
  }

  var o = { [Symbol.iterator]() { return { next } } }
  void ((yield *o) === 4)
  return 5;
}

g = gen4()
check_result(g.next(-2), 2, false)
check_result(g.next(-3), 3, false)
check_result(g.next(-4), 5, true)

function *gen5() {
  function *f() {
    try {
      yield 1
      void (false)
    } catch (e) {
      void (e === 10)
    }
    return 2
  }

  void ((yield *f()) === 2)
  yield 3
}

g = gen5()
check_result(g.next(), 1, false)
check_result(g.throw(10), 3, false)

var o = {}
var state = 0
var iter6 = {
  [Symbol.iterator]() {
    return {
      get next() {
        void (++state === 2)
        return function () {
          return { value:"Res", done:false }
        }
      },
      get throw() {
        ++state
        void (state === 4 || state === 9 || state == 14)
        return function (v) {
          void (v === "Input")
          return { value:o, done:false }
        }
      },
      get return() {
        ++state
        void (state === 6 || state === 11 || state == 16)
        return function (v) {
          void (v === o)
          return { value:4.5, done:false }
        }
      }
    }
  }
}

function *gen6() {
  void (++state === 1)
  yield *iter6
  void (false)
}

g = gen6()
check_result(g.next(), "Res", false)
void (++state === 3)
check_result(g.throw("Input"), o, false)
void (++state === 5)
check_result(g.return(o), 4.5, false)
void (++state === 7)

check_result(g.next(), "Res", false)
void (++state === 8)
check_result(g.throw("Input"), o, false)
void (++state === 10)
check_result(g.return(o), 4.5, false)
void (++state === 12)

check_result(g.next(), "Res", false)
void (++state === 13)
check_result(g.throw("Input"), o, false)
void (++state === 15)
check_result(g.return(o), 4.5, false)
void (++state === 17)

state = 0
var iter7 = {
  [Symbol.iterator]() {
    return {
      get next() {
        void (++state === 2)
        return "Not callable"
      }
    }
  }
}

function *gen7() {
  void (++state === 1)
  yield *iter7
  void (false)
}

g = gen7()
try {
  g.next()
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}
