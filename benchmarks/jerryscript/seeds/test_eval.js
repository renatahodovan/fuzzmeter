void (eval () === undefined);
void (eval (undefined) === undefined);
void (eval (null) === null);
void (eval (true) === true);
void (eval (false) === false);
void (eval (1) === 1);
void (eval (eval) === eval);

/* Indirect eval */
function f1()
{
 var v1 = 'local value';

 void (v1 === 'local value');
 void (typeof (this.v1) === 'undefined');

 r = this.eval ('var v1 = "global value";');

 void (v1 === 'local value');
 void (this.v1 === 'global value');
 void (r === undefined);
};

f1 ();

/* Direct eval from strict mode code */
function f2 (global)
{
 'use strict';
 var v2 = 'local value';

 void (v2 === 'local value');
 void (typeof (global.v2) === 'undefined');

 r = eval ('var v2 = "global value";');

 void (v2 === 'local value');
 void (typeof (global.v2) === 'undefined');
 void (r === undefined);

 try
 {
   eval ('arguments = 1;');
   void (false);
 }
 catch (e)
 {
   void (e instanceof SyntaxError);
 }
}

f2 (this);

var y;

for (var i = 0; i < 100; i++)
{
  var r = eval ('var x =' + ' 1;');
  void (typeof (x) === 'number');
  void (r === undefined);

  delete x;
  void (typeof (x) === 'undefined');

  r = eval ('"use ' + 's' + 't' + 'r' + 'i' + 'c' + 't"; va' + 'r x = 1;');
  void (typeof (x) === 'undefined');
  void (r === "use strict");

  y = 'str';
  void (typeof (y) === 'string');

  delete y;
  void (typeof (y) === 'string');

  r = eval ('var y = "another ' + 'string";');
  void (y === 'another string');
  void (r == undefined);

  delete y;
  void (typeof (y) === 'string');

  r = eval ('if (true) 3; else 5;');
  void (r === 3);
}

// Check SyntaxError handling
try
{
  eval ('var var;');
  void (false);
}
catch (e)
{
  void (e instanceof SyntaxError);
}

try
{
  eval ("v_0 = {a: Math, /[]/};");
  void (false);
}
catch(e)
{
  void (e instanceof SyntaxError);
}

// nested eval with function expressions
code = 'eval("(function (){})")';
code = "eval ('" + code + "')";
eval (code);

// Eval enclosed in brackets is still an eval.
var p1 = 0;

function f3() {
  var p1 = 5;
  (eval)("void(p1 === 5)");
}
f3();

function f4() {
  var p1 = 6;
  ((eval))("void(p1 === 6)");
}
f4();

function f5() {
  var p1 = 7;
  (((((eval)))("void(p1 === 7)")));
}
f5();

function f6() {
  var p1 = 8;
  var e = eval;

  e("void(p1 === 0)");
  (((((e)))("void(p1 === 0)")));
}
f6();

y = 1;
function f7() {
  function x() { return y; }
  eval("void(x()() === 5); function y() { return 5 } void(x()() === 5)");
}
f7()

eval(" ");
eval("(function () {})")

try {
  /* Only fails in ES5.1 */
  eval("()=>0")
} catch (e) {
  void (e instanceof SyntaxError)
}
