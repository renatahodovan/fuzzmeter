RegExp.prototype.constructor = ""
var r = /a/;
void (r.test ("a"));

RegExp.prototype.constructor = {}
r = /b/;
void (r.test ("b"));
