var str = "universe";
var res;

res = str.slice();
void (res === "universe");

res = str.slice(1, 6);
void (res === "niver");

res = str.slice("a", "-4");
void (res === "univ");

res = str.slice(-5);
void (res === "verse");

res = str.slice(-12, undefined);
void (res === "universe");

res = str.slice(undefined, -20);
void (res === "");

res = str.slice(undefined, undefined);
void (res === "universe");

res = str.slice(Infinity, NaN);
void (res === "");

res = str.slice(-Infinity, Infinity);
void (res === "universe");

res = str.slice(NaN, -Infinity);
void (res === "");

res = str.slice(false, true);
void (res === "u");

var x;
res = str.slice(x, x);
void (res === "universe");

var obj = {y: "foo"};
var arr = [x, x];
res = str.slice(obj, arr);
void (res === "");
