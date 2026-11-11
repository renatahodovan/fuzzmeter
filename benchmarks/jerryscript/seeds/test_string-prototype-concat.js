// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.concat, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.concat, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.concat, 'length').writable === false);

// simple checks
var s1 = "Hello ";
var s2 = "world!";
var s3 = " ";
void (s1.concat(s2, s3, 3, 10, "  ", ".") === "Hello world! 310  .");
void ("Hello ".concat(s1) === "Hello Hello ");

void (s1.concat(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9) === "Hello 012345678901234567890123456789");

void ("".concat() === "");

// check unicode
void ("\u0041".concat("\u0041", "\u1041") === "\u0041\u0041\u1041");
void ("\u0041\u1D306A".concat("\u0041", "\u1041") === "\u0041\u1D306A\u0041\u1041");

// check undefined
var y;
void ("Check ".concat(y) === "Check undefined");

// check toString error in this object
var y = {};
y.toString = function () { throw new ReferenceError ("foo");}
y.concat = String.prototype.concat;
try {
  y.concat("cat");
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}

// check toString error in arguments
var x = {};
x.toString = function () { throw new ReferenceError ("foo");}
try {
  "a".concat(x);
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
