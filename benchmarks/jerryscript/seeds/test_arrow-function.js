function must_throw (str)
{
  try
  {
    eval ("switch (1) { default: " + str + "}");
    void (false);
  }
  catch (e)
  {
  }

  try
  {
    eval (str);
    void (false);
  }
  catch (e)
  {
  }
}

function must_throw_strict (str)
{
  try
  {
    eval ("'use strict'; switch (1) { default: " + str + "}");
    void (false);
  }
  catch (e)
  {
  }

  try
  {
    eval ("'use strict'; " + str);
    void (false);
  }
  catch (e)
  {
  }
}

switch (1)
{
default:

  var func = x => { return x + 3 }
  void (func(5) == 8);

  a => 5 /* no semicolon after */

  void (((x =>
    x + 1))(4) == 5)

  void ((a => a += 3, b => b -= 3)(4) == 1);

  func = true ? x=>x+2:y=>y-2
  void (func(10) == 12);

  func = arguments =>
    { return arguments + 4; }
  void (func(2) == 6);

  func = (
          ) => { return typeof
    arguments
  }
  void (func() === "undefined");

  if (a => 0)
  {
  }
  else
  {
    void (false);
  }

  void ((
    (
    static
    ,
    package
    ) => static + package
  ) (2, 12) == 14);

  var global_var = 7;

  void ((
    (
    static
    ,
    package
    ) => { global_var = 5; return static + package }
  )(4, 5) == 9);

  void (global_var == 5);

  func = (x , y) => {}
  void (func() === undefined)

  void ((x => y => z => 6)()()() == 6)

  func = x => x - 6
  var func2 = y => func(y)
  void (func2 (17) == 11)

  func = (m) => m++
  void (func (4) == 4)

  func = () =>
    ((([0,0,0])))
  void (func ().length == 3);

  func = (a = 5, b = 7 * 2) => a + b;
  void (func() == 19);
  void (func(1) == 15);

  func = (a = Math.cos(0)) => a;
  void (func() == 1);
}

must_throw ("var x => x;");
must_throw ("(()) => 0");
must_throw ("((x)) => 0");
must_throw ("(((x))) => 0");
must_throw ("(x==6) => 0");
must_throw ("(x y) => 0");
must_throw ("x\n => 0");
must_throw ("this => 0");
must_throw ("(true) => 0");
must_throw ("()\n=>5");
must_throw ("3 + x => 3");
must_throw ("3 || x => 3");
must_throw ("a = 3 || (x,y) => 3");
must_throw ("x => {} (4)");
must_throw ("!x => 4");
must_throw ("x => {} = 1");
must_throw ("x => {} a = 1");
must_throw ("x => {} ? 1 : 0");
must_throw ("(x,x,x) => 0");
must_throw ("(x,x,x) => { }");
must_throw_strict ("(package) => 0");
must_throw_strict ("(package) => { return 5 }");
must_throw_strict ("(x,x,x) => 0");
must_throw_strict ("(x,x,x) => { }");

var f = (a) => 1;
void (f() === 1);

var f = (a => 2);
void (f() === 2);

var f = ((((a => ((3))))));
void (f() === 3);

var f = (((a) => 4));
void (f() === 4);

var f = (a,b) => 5;
void (f() === 5);

var f = (((a,b) => 6));
void (f() === 6);

var f = ((a,b) => x => (a) => 7);
void (f()()() === 7);

var f = (((a=1,b=2) => ((x => (((a) => 8))))));
void (f()()() === 8);

var f = () => {};

void (f.hasOwnProperty('caller') === false);
void (f.hasOwnProperty('arguments') === false);

must_throw("var f = () => {}; f.caller")
must_throw("var f = () => {}; f.arguments")
must_throw("var f = () => {}; f.caller = 1")
must_throw("var f = () => {}; f.arguments = 2")
