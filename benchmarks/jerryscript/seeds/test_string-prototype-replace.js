void ("abcabc".replace("bc", ":") === "a:abc");
void ("hello".replace("", ":") === ":hello");
void ("hello".replace("h", "") === "ello");
void ("".replace("", "h") === "h");

void ("xabcxabcx".replace (/abc/g, "[$&][$`][$']") === "x[abc][x][xabcx]x[abc][xabcx][x]x");
void ("abc".replace (/a(b)c|d()/, "[$1][$01][$2][$02][$99][$123][$012]") === "[b][b][][][$99][b23][b2]");
void ("abc".replace("abc", "$x$$5$0$00$") === "$x$5$0$00$");

void ("#x#".replace("x", "$1") === "#$1#");
void ("#x#".replace(/(x)/, "$1$2") === "#x$2#");
void ("#x#".replace(/(x)/, "$01$02$11$20") === "#x$02x1$20#");
void ("#xy#".replace(/(x)((((((((((y))))))))))/, "$07|$20|$11|$12|$110|$99|$011") === "#y|y0|y|x2|y0|y9|x1#");
void ("#xy#".replace(/(x)((((((((y))))))))/, "$00|$01|$011|$090|$10|$99") === "#$00|x|x1|y0|x0|y9#");

void ("a true true story".replace(true) === "a undefined true story");
void ("1234".replace(23, 32) === "1324");

void ("abcabc".replace(/bc/, ":") === "a:abc");
void ("axbcxx".replace(/x*/g, ":") === ":a::b:c::");

void ("".replace(/|/g,"஻") === "஻");
void ("஻BB8B@abXde^".replace(/a/g,"$஻Bce((/a%") === "஻BB8B@$஻Bce((/a%bXde^");
void ("abcab".replace(/a/g,"˙Ł$Đ") === "˙Ł$Đbc˙Ł$Đb");
void ("˙Ł$Đbc˙Ł$Đb".replace("Ł$","ab") === "˙abĐbc˙Ł$Đb");

void (String.prototype.replace.call (12321, /2/g, ".") === "1.3.1");

try
{
  String.prototype.replace.call (null, "u", ".");
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}

void ("98765".replace(76, function () { return {}; }) === "98[object Object]5");

function concat_arguments()
{
  var str = "";
  for (var i = 0; i < arguments.length; i++)
  {
    str += "[" + arguments[i] + "]";
  }
  return str;
}

void ("abcdabcd".replace("cd", concat_arguments) === "ab[cd][2][abcdabcd]abcd");
void ("abcdef".replace (/a((b)c)|d()/, concat_arguments) === "[abc][bc][b][undefined][0][abcdef]def");

try
{
  "x".replace("x", function() { throw "MyError"; });
  void (false);
}
catch (e)
{
  void (e === "MyError");
}

void ("\ud801\udc00".replace("\ud801", "#") === "#\udc00");
void ("\ud801\udc00".replace("\udc00", "#") === "\ud801#");

var global = this;

function case1()
{
  void (this === global);
  return "y";
}

function case2()
{
  "use strict";
  void (this === undefined);
  return "y";
}

void ("x".replace("x", case1) === "y");
void ("x".replace("x", case2) === "y");

var regexp = /r/g;

Object.defineProperty(regexp, "lastIndex", {
  configurable : false,
  enumerable : false,
  value : 0,
  writable : false
});

try {
  "r".replace (regexp, "x");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "str".replace ({toString: function () {throw "abrupt search toString"}}, "");
  void (false);
} catch (e) {
  void (e === "abrupt search toString");
}

try {
  "str".replace ("str", {toString: function () {throw "abrupt search toString"}});
  void (false);
} catch (e) {
  void (e === "abrupt search toString");
}

try {
  "str".replace ("str", function () {return {toString: function () {throw "abrupt replacer toString"}}});
  void (false);
} catch (e) {
  void (e === "abrupt replacer toString");
}

var r = /./;
r.lastIndex = {
  valueOf: function() {
    throw "abrupt lastIndex"
  }
}

try {
  "a".replace(r, "b");
  void (false);
} catch (e) {
  void (e === "abrupt lastIndex");
}
