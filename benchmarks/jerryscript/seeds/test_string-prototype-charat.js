// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.charAt, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.charAt, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.charAt, 'length').writable === false);

void (String.prototype.charAt.length === 1);

// check empty string
void (String.prototype.charAt.call(new String()) === "");

// check NaN
void ("hello world!".charAt(NaN) === "h");

// check Object
void (String.prototype.charAt.call({})  === "[");

// simple checks
void ("hello world!".charAt(0) === "h");

void ("hello world!".charAt(1) === "e");

// check +-Inf
void ("hello world!".charAt(-Infinity) === "");

void ("hello world!".charAt(Infinity) === "");

void ("hello world!".charAt(11) === "!");

void ("hello world!".charAt(12) === "");

// check unicode
void ("hello\u000B\u000C\u0020\u00A0world!".charAt(8) === "\u00A0");

void ("hello\uD834\uDF06world!".charAt(6) === "\uDF06");

void ("hell\u006F\u006F w\u006F\u006Frld!".charAt(8) === "\u006F");

void ("\u00A9\u006F".charAt(2) === "");

// check negative
void ("hello world!".charAt(-1) === "");

void ("hello world!".charAt(-9999999) === "");

void ("hello world!".charAt(-0) === "h");

// check undefined
void ("hello world!".charAt(undefined) === "h");

// check booleans
void ("hello world!".charAt(true) === "e");

void ("hello world!".charAt(false) === "h");

// check this is undefined
try {
  String.prototype.charAt.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check this is null
try {
  String.prototype.charAt.call(null);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check coercible - undefined
try {
  void (true.charAt() === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  void (String.prototype.charAt.call(null, 0) === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.charAt.call(true, 1) === "r");

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.charAt.call(test_object, 1) === "o");

// check coercible - Number
void (String.prototype.charAt.call(123, 2) === "3");
