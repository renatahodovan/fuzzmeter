function F(){}
var obj = Reflect.construct(RegExp, ["baz","g"], F);
void (RegExp.prototype.exec.call(obj, "foobarbaz")[0] === "baz")
void (obj.lastIndex === 9)
void (obj instanceof F);
