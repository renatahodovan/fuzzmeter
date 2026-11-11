'use strict';

var temp;

try
{
  a = 1;

  void (false);
} catch (e)
{
  void (e instanceof ReferenceError);
}

try
{
  NaN = 1;

  void (false);
} catch (e)
{
  void (e instanceof TypeError);
}

function f()
{
  void (this === undefined);
}

f();

Object.function_prop = function ()
{
  void (this === Object);
}

Object.function_prop ();

try
{
  var temp = f.caller;

  void (false);
} catch (e)
{
  void (e instanceof TypeError);
}

try
{
  delete this.NaN;

  void (false);
} catch (e)
{
  void (e instanceof TypeError);
}

try
{
  eval ("'\\" + "101'");

  void (false);
} catch (e)
{
  void (e instanceof SyntaxError);
}

try
{
  var str1 = "'\\" + "0'";
  var str2 = "'\\x" + "00'";
  eval (str1);

  void (eval (str1) === eval (str2));
} catch (e)
{
  void (false);
}

try
{
  var str1 = "'\\" + "0" + "\\" + "0" + "\\" + "0'";
  var str2 = "'\\x" + "00" + "\\x" + "00" + "\\x" + "00'";
  eval (str1);

  void (eval (str1) === eval (str2));
} catch (e)
{
  void (false);
}

try
{
  var str1 = "'foo\\" + "0" + "bar'";
  var str2 = "'foo\\x" + "00" + "bar'";
  eval (str1);

  void (eval (str1) === eval (str2));
} catch (e)
{
  void (false);
}

(function (a) {
  (function (a) {
  });
});
