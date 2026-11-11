/* This test async prototype. */

var proto1 = Object.getPrototypeOf(async () => {})
var proto2 = Object.getPrototypeOf(async function () {})

void (proto1 === proto2)
void (typeof proto1 === "object")
void (proto1[Symbol.toStringTag] === "AsyncFunction")
void (typeof proto1.constructor === "function")
void (proto1.constructor.name === "AsyncFunction")

var successCount = 0
var f = proto1.constructor("p", "void(await p === 'Res'); successCount++")
f(Promise.resolve("Res"))

function __checkAsync() {
  void (successCount === 1)
}
