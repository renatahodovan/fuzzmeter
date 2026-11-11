void ((function([a], b, {c}) {}).length === 3);

function f([a = "x", b = "y", c = "z"])
{
  void (a === "a");
  void (b === "b");
  void (c === "z");
}
f("ab")

function g({ ["x" + "y"]: { a = 4, b = 5 }, })
{
  void (a === 1);
  void (b === 5);
}
g({ xy: { a:1 } });

function h([,,a,,b,,])
{
  void (a === 3);
  void (b === 5);
}
h([1,2,3,4,5,6,7,8])

function i([a] = [42], b = a)
{
  void (a === 42);
  void (b === 42);
}
i();

function j(a, [[b = a, [c] = [b], { d } = { d:eval("c") }], e = d + 1] = [[]])
{
  void (a === 8);
  void (b === 8);
  void (c === 8);
  void (d === 8);
  void (e === 9);
}
j(8);

function k([a = function() { return a; }])
{
  void (typeof a === "function");
  void (a() === a);
}
k([]);

function l(a = 0, ...[b, c = 1, d = 4])
{
  void (a === 1);
  void (b === 2);
  void (c === 3);
  void (d === 4);
}
l(1,2,3);

Function("{a, x:b}","[c]", "{ 'dd':d, e = Math.cos(0)}",
  "void(a === 1);" +
  "void(b === undefined);" +
  "void(c === 3);" +
  "void(d === 4);" +
  "void(e === 1);"
)({a:1, b:3}, [3], {a:1, b:2, dd:4});

function m()
{
  var prop_name = "x";
  var def_val = 123;

  function g({[prop_name]: a, b = def_val })
  {
    void (a === 12);
    void (b === 123);
  }

  g({ x:12 })
}
m();
