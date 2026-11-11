Array.prototype.splice(Function.prototype, 1, this);
Object.freeze(Array.prototype);
var res = (new String("Hello")).split(new RegExp());
void (res.length == 5);
