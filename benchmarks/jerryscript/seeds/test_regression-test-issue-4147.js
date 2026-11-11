var asyncFunProto = Object.getPrototypeOf (async function() {});
void (Object.prototype.toString.call (asyncFunProto) === "[object AsyncFunction]")
