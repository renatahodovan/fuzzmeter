// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.match, 'length').configurable === length_configurable());
void (Object.getOwnPropertyDescriptor(String.prototype.match, 'length').enumerable === false);
void (Object.getOwnPropertyDescriptor(String.prototype.match, 'length').writable === false);

function match_equals (match_result, expected)
{
  if (match_result.length !== expected.length)
  {
    return false;
  }

  for(var i = 0; i < expected.length; i++)
  {
    if (match_result[i] !== expected[i])
    {
      return false;
    }
  }

  return true;
}

void (match_equals ("hello".match("o"), ["o"]));
void ("hello".match(/ /g) == void 0);

void (match_equals ("hello".match(/o/), ["o"]));

void (match_equals ("hello".match(/l/), ["l"]));
void (match_equals ("hello".match(/l/g), ["l", "l"]));

void ("".match(/a/g) == void 0);

void ("".match() !== void 0);

void (match_equals ("".match(), [""]));
void (match_equals ("".match(undefined), [""]));
void (match_equals ("".match(""), [""]));

void (match_equals ("test 1, test 2, test 3, test 45".match(/[0-9]+/g), ["1", "2", "3", "45"]));

var re = new RegExp("", "g");
void (match_equals ("a".match(re), ["", ""]));


/* Check Object coercible */
try {
  String.prototype.match.call(undefined, "");
  void (false);
}
catch (e)
{
  void (e instanceof TypeError);
}

/* Check toString conversion */
try {
  var obj = { toString: function() { throw new ReferenceError("foo"); } };
  String.prototype.match.call(obj, "");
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
  "".match (obj);
  void (false);
}
catch (e)
{
  void (e instanceof ReferenceError);
  void (e.message === "foo");
}

/* Check if lastIndex is set to 0 on start */
var re = /a/g;
re.lastIndex = 3;

void (match_equals ("a".match(re), ["a"]));

class NewRegExp extends RegExp {
  [Symbol.match](str) {
      var result = RegExp.prototype[Symbol.match].call(this, str);
      var successful = 0;
      if (result) {
          successful = 1;
      }
      return successful;
  }
}

var str = 'This is a random string.';
var regexp = new NewRegExp(/[A-Z]/g);
void (str.match(regexp) === 1);

try {
String.prototype.match.call(null, regexp);
void (false);
} catch (e) {
void (e instanceof TypeError);
}

var regexp2 = /[A-Z]/g;
regexp2[Symbol.match] = "foo";

try {
str.match(regexp2);
void (false);
} catch (e) {
void (e instanceof TypeError);
}

Object.defineProperty (regexp2, Symbol.match, { get () { throw 5 }});

try {
str.match(regexp2);
void (false);
} catch (e) {
void (e === 5);
}

var wrong_sytnax = "str.match(/[A-5]/g";

try {
eval(wrong_sytnax);
void (false);
} catch (e) {
void (e instanceof SyntaxError);
}

delete(RegExp.prototype[Symbol.match]);

try {
str.match(regexp);
void (false);
} catch (e) {
void (e instanceof TypeError);
}

var regexp3 = "foo";
RegExp.prototype[Symbol.match] = 3;

try {
str.match(regexp3);
void (false);
} catch (e) {
void (e instanceof TypeError);
}
