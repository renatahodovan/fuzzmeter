var res = "".split();
void (res[0] === "");

res = "foo".split();
void (res[0] === "foo");

var str = "foo//bar/baz//foo";
res = str.split("");

void (res.length === 17);
for (var i = 0; i < res.length; i++)
{
  void (res[i] === str[i]);
}

res = str.split("", "foo");
void (res.length === 0);

res = str.split("", "4");
void (res.length === 4);
for (var i = 0; i < res.length; i++)
{
  void (res[i] === str[i]);
}

res = str.split(undefined, undefined)
void (res.length === 1);
void (res[0] === "foo//bar/baz//foo");

res = str.split("a", false);
void (res.length === 0);

res = str.split("a", true);
void (res.length === 1);
void (res[0] === "foo//b");

res = str.split("a", NaN);
void (res.length === 0);

res = str.split(["o"])
void (res.length === 5);
void (res[0] === "f");
void (res[1] === "");
void (res[2] === "//bar/baz//f");
void (res[3] === "");
void (res[4] === "");

res = str.split(["o", "/"]);
void (res.length === 1);
void (res[0] === "foo//bar/baz//foo");

res = str.split("a", ["2"]);
void (res.length === 2);
void (res[0] === "foo//b");
void (res[1] === "r/b");

res = str.split("a", ["2", "3"]);
void (res.length === 0);

var obj = {x: 12, b: undefined};
res = str.split(obj, 4);
void (res.length === 1);
void (res[0] === "foo//bar/baz//foo");

res = str.split("o", obj);
void (res.length === 0);

res = str.split(false, true);
void (res.length === 1);
void (res[0] === "foo//bar/baz//foo");

res = str.split(/\/\//);
void (res.length === 3);
void (res[0] === "foo");
void (res[1] === "bar/baz");
void (res[2] === "foo");

res = str.split(/\/\//, 1);
void (res.length === 1);
void (res[0] === "foo");

str = "fo123o12bar";
res = str.split(12, undefined);
void (res.length === 3);
void (res[0] === "fo");
void (res[1] === "3o");
void (res[2] === "bar");

str = "aaabababaab";
res = str.split(/aa+/);
void (res.length === 3);
void (res[0] === "");
void (res[1] === "babab");
void (res[2] === "b");

str = "A<B>bold</B>and<CODE>coded</CODE>";
res = str.split(/<(\/)?([^<>]+)>/);
void (res.length === 13);
var expected = ["A", undefined, "B", "bold", "/", "B", "and", undefined, "CODE", "coded", "/", "CODE", ""];
for (var i = 0; i < res.length; i++)
{
  void (res[i] === expected[i]);
}

/* Check Object coercible */
try {
  String.prototype.split.call(undefined, "");
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}

/* Check toString conversion */
try {
  var obj = { toString: function() { throw new ReferenceError("foo"); } };
  String.prototype.split.call(obj, "");
  void (false);
}
catch (e)
{
  void (e instanceof ReferenceError);
  void (e.message === "foo");
}

/* Check Invalid RegExp */
try {
  var obj = { toString: function() { throw new ReferenceError("foo"); } };
  "".split(obj);
  void (false);
}
catch (e)
{
  void (e instanceof ReferenceError);
  void (e.message === "foo");
}

var str = "foo//bar/baz//foo";
res = str.split("a", Infinity);
void (res.length === 0);

res = str.split(/\/\//, -1);
void (res.length === 3);
void (res[0] === "foo");
void (res[1] === "bar/baz");
void (res[2] === "foo");
