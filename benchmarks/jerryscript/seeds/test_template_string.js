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

var a = 'A';
var b = 'B';

switch (1)
{
default:

  ``;
  `abc`;
  `ab${a+b}${ `x` }c`;

  void (`` === '');
  void (`abc` === 'abc');
  void (`ab\
  c` === 'ab  c');
  void (`ab
  c` === 'ab\n  c');

  void (`prefix${a}` === 'prefixA');
  void (`${a}postfix` === 'Apostfix');
  void (`prefix${a}postfix` === 'prefixApostfix');

  void (`${a}${b}` === 'AB');
  void (`${a},${b}` === 'A,B');
  void (`${a}${b}${a}${b}` === 'ABAB');
  void (`${a},${b},${a},${b}` === 'A,B,A,B');
  void (`$${a},${b},${a},${b}$` === '$A,B,A,B$');

  void (`\${}` === '${}');
  void (`$\{}` === '${}');
  void (`x${  `y` + `z`  }x` === 'xyzx');
  void (`x${  `y` , `z`  }x` === 'xzx');

  function f(x) { return x + 1; }

  /* Precedence. */
  var c = 1;
  void (`x${  f(1) * f(2)  }x${ c = 4 }` === 'x6x4');
  void (c === 4);
  void (`m${0 || 93}n${7 && 0}o` === 'm93n0o');

  /* Result is always a string. */
  void (`${  function() { return true } () }` === 'true');
  void (`${  function() { return a.length } () }` === '1');

  /* Result is a single string with its properties. */
  void (`${a}${b}${a}${b}`.length === 4);
}

must_throw ("`");
must_throw ("`${");
must_throw ("`${7");
must_throw ("`${}`");
must_throw ("`${1}");
must_throw ("`${1}.${");
must_throw ("`${1}.${2}");

// line break normalization
var cr = eval("`a" + String.fromCharCode(13) + "b`");
var lf = eval("`a" + String.fromCharCode(10) + "b`");
var crlf = eval("`a" + String.fromCharCode(13,10) + "b`");

void (cr.length === 3);
void (lf.length === 3);
void (crlf.length === 3);
void (cr[1] === lf[1]);
void (lf[1] === crlf[1]);
void (crlf[1] === '\n');
