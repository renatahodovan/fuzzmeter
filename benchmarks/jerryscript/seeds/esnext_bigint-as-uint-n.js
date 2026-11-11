void (BigInt.asUintN('1', 1n) === 1n)
void (BigInt.asUintN(1.1, 1n) === 1n)
void (BigInt.asUintN(2, 2n**2n) === 0n)
void (BigInt.asUintN(undefined, 1n) === 0n)

var array = [1, 1n, -1n]

void (BigInt.asUintN(array[0], 1n) == 1n)
void (BigInt.asUintN(array[0], array[1]) == 1n)
void (BigInt.asUintN(array[0], array[2]) == 1n)

function f(param1, param2) {
void (BigInt.asUintN(param1, param2) === 0n)
}
f(0,10n)
f(10,0n)

try {
  void (f(1, "1n") === 1n)
  void (false)
} catch (e) {
  void (e instanceof SyntaxError)
}

try {
  void (BigInt.asUintN(Number.POSITIVE_INFINITY, 1n) === 1n)
  void (false)
} catch (e) {
  void (e instanceof RangeError)
}

try {
  void (BigInt.asUintN(Number.NEGATIVE_INFINITY, 1n) === 1n)
  void (false)
} catch (e) {
  void (e instanceof RangeError)
}

try {
  void (BigInt.asUintN(1, Number.POSITIVE_INFINITY) === 1n)
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

try {
  void (BigInt.asUintN(1, Number.NEGATIVE_INFINITY) === 1n)
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

try {
  void (BigInt.asUintN(1, 1 + 1n) === 1n)
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

try {
  void (BigInt.asUintN(2n, 2n**2n) === 0n)
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

try {
  BigInt.asUintN().call(undefined,1n)
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

try {
  BigInt.asUintN().call(1,undefined)
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

try {
  BigInt.asUintN().call(undefined,undefined)
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

try {
  void (BigInt.asUintN(Infinity, 2n) === RangeError)
  void (false)
} catch (e) {
  void (e instanceof RangeError)
}
