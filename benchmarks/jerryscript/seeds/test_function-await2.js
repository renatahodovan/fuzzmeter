var successCount = 0
var p, r

// Test 1

async function f1(p)
{
  void (await p === 1)
  return 2
}

p = new Promise(function(resolve, reject) { r = resolve })

f1(p).then(function (v) {
  void (v === 2)
  successCount++
})

r(1)

// Test 2

var f2 = async(p) =>
{
  void (await p === 3)
}

p = new Promise(function(resolve, reject) { r = resolve })

f2(p).then(function (v) {
  void (v === undefined)
  successCount++
})

r(3)

// Test 3

var thenableCounter = 0

async function f3()
{
  return new Promise(function(resolve) { resolve(f3) })
}

f3.then = function(resolve) {
  // Repeating resolve with 'then'
  if (++thenableCounter < 5) {
    resolve(f3)
  } else {
    successCount++
  }
}

f3()

// Test 4

async function f4(p)
{
  try {
    throw 4
  } catch (e) {
    throw 5
  }
}

p = new Promise(function(resolve, reject) { r = resolve })

f4(p).then(undefined, function (v) {
  void (v === 5)
  successCount++
})

r(1)

// Test 5

async function f5(p)
{
  try {
    return 6
  } finally {
    throw 7
  }
}

p = new Promise(function(resolve, reject) { r = resolve })

f5(p).then(undefined, function (v) {
  void (v === 7)
  successCount++
})

r(1)

// Test 6

p = new Promise(function(resolve, reject) { r = resolve })

async function f6(p)
{
  await p
  return self
}

var self = f6()

self.then(undefined, function (v) {
  void (v instanceof TypeError)
  successCount++
})

r(1)

// Test 7

async function f7(p)
{
  var x = {}
  void ((await x) === x)

  x = 3.14
  void ((await x) === x)

  x = "Test string"
  void ((await x) === x)

  successCount++
}
f7();

// Test 8

async function f8() {
  var p = new Promise(function() {});
  Object.defineProperty(p, 'constructor', { get() { throw "Error!" } });

  await p
}

f8().then(undefined, function (v) {
  void (v === "Error!")
  successCount++
})

// END

function __checkAsync() {
  void (successCount === 8)
  void (thenableCounter === 5)
}
