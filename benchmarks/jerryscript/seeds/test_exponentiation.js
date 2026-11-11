var two = 2
var three = 3

// Precedence (right-to-left) tests
void (2 ** 3 ** 2 === 512)
void ((2 ** 3) ** 2 === 64)
void (2 ** (3 ** 2) === 512)
void (two ** three ** two === 512)
void ((two ** three) ** two === 64)
void (two ** (three ** two) === 512)

void (2 ** 2 * 3 ** 3 === 4 * 27)
void (two ** two * three ** three === 4 * 27)

var a = 3
void ((a **= 3) === 27)
void (a === 27)

a = 2
void ((a **= a **= 2) === 16)
void (a === 16)

function assertThrows(src) {
  try {
    eval(src)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

assertThrows("-2 ** 2")
assertThrows("+a ** 2")
assertThrows("!a ** 2")
assertThrows("~a ** 2")
assertThrows("void a ** 2")
assertThrows("typeof a ** 2")
assertThrows("delete a ** 2")
assertThrows("!(-a) ** 2")

void ((-2) ** 2 === 4)

a = 3
void ((-+-a) ** 3 === 27)

a = 0
void ((!a) ** 2 === 1)

a = 0
void (isNaN((void a) ** 3))

a = -4
void (++a ** 2 === 9)
void (a === -3)

a = -2
void (a-- ** 2 === 4)
void (a === -3)
