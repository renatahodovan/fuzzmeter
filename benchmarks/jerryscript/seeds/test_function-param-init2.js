function f(a, b = a)
{
  function a() { return 2; }

  void (a() === 2);
  void (b === 1)
}
f(1);

function g(a, b = a)
{
  function a() { return 2; }

  eval("void(a() === 2)");
  eval("void(b === 1)");
}
g(1);

var x = 1;
function h(a = x) {
  void (x === undefined);
  var x = 2;
  void (a === 1);
  void (x === 2);
}
h();

x = function() { return 4; }
let y = 6;

function i(a = x() / 2, b = (y) + 2, c = typeof z) {
  let y = 10;
  let z = 11;

  function x() { return 5; }

  void (a === 2);
  void (x() === 5);
  void (b === 8);
  void (c === "undefined");
  void (y === 10);
  void (z === 11);
}
i();

var arguments = 10;
function j(a = arguments[1])
{
  void (a === 2);
  a = 3;
  void (arguments[0] === undefined)
}
j(undefined,2);

function k(a = 2)
{
  let d = 5;
  void (d === 5);
  eval("void(a === 2)");
}
k();

function l(a = 3)
{
  const d = 6;
  void (d === 6);
  eval("void(a === 3)");
}
l();

function m(a, b = 2)
{
  void (a === 1);
  void (arguments[0] === 1);
  void (b === 2);
  void (arguments[1] === undefined);

  a = 8;
  b = 9;

  void (a === 8);
  void (arguments[0] === 1);
  void (b === 9);
  void (arguments[1] === undefined);
}
m(1);
