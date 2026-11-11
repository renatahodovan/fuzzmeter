var str = "";
var a = {valueOf: function() { str += "a"; return 1;}};
var b = {valueOf: function() { str += "b"; return NaN;}};
var c = {valueOf: function() { str += "c"; return 2;}};

Math.min (a, b, c);
void (str === "abc");

str = "";
Math.max (a, b, c);
void (str === "abc");

str = "";
Math.pow(b,a);
void (str === "ba");

str = "";
Math.atan2(b,a);
void (str === "ba");
