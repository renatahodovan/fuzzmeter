var y = 0
var prot = Object.getPrototypeOf(/ /)

prot.setY = function (v) { y = v }

void (y === 0)
// Since arrow function is an assignment expression, this affects certain constructs
var f = x => {}
/ /.setY(5)
void (y === 5)

var s
// This is not a function call
void (eval("s = x => { return 1 }\n(3)") === 3)
void (typeof s === "function")

// This is a function call
void (eval("s = function () { return 1 }\n(3)") === 1)
void (s === 1)

var f = 5 ? x => 1 : x => 2
void (f() === 1)

var f = [x => 2][0]
void (f() === 2)

var f = 123; f += x => y
void (typeof f === "string")

// Comma operator
void (eval("x => {}, 5") === 5)
