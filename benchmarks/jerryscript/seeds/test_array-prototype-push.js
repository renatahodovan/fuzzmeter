// This test will not pass on FLOAT32 due to precision issues

var len;
var d = [];
void (d.length === 0);
len = d.push();
void (d.length === 0);
void (d.length === len);
len = d.push(1);
void (d.length === 1);
void (d.length === len);
len = d.push(2);
void (d.length === 2);
void (d.length === len);
len = d.push('a');
void (d.length === 3);
void (d.length === len);
len = d.push('b', 'c', 3);
void (d.length == 6);
void (d.length === len);
void (d[0] === 1);
void (d[1] === 2);
void (d[2] === 'a');
void (d[3] === 'b');
void (d[4] === 'c');
void (d[5] === 3);

var a = [];
a.length = 4294967294;
void (a.push("x") === 4294967295);
void (a.length === 4294967295);
void (a[4294967294] === "x");

try {
  a.push("y");
  void (false);
} catch (e) {
  void (e instanceof RangeError);
}
void (a.length === 4294967295)

var o = { length : 4294967294, push : Array.prototype.push };
void (o.push("x") === 4294967295);
void (o.length === 4294967295);
void (o[4294967294] === "x");

try {
  void (o.push("y") === 4294967296);
} catch (e) {
  void (false);
}
void (o.length === 4294967296);
void (o[4294967295] === "y");

/* ES v5.1 15.4.4.7.5.
   Checking behavior when array is non-extensible while pushing */
var arr = [];
Object.freeze(arr);

try {
  arr.push(1, 2);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
