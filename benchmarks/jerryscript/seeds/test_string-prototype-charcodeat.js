// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.charCodeAt, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.charCodeAt, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.charCodeAt, 'length').writable === false);

void (String.prototype.charCodeAt.length === 1);

// check empty string
void (isNaN(String.prototype.charCodeAt.call(new String())));

// check Object with NaN pos
void (String.prototype.charCodeAt.call({}) === 91);

// simple checks
void ("hello world!".charCodeAt(0) === 104);

void ("hello world!".charCodeAt(1) === 101);

void ("HELLO WORLD".charCodeAt(10) === 68);

// check +-Inf
void (isNaN("hello world!".charCodeAt(-Infinity)));

void (isNaN("hello world!".charCodeAt(Infinity)));

void ("hello world!".charCodeAt(11) === 33);

void (isNaN("hello world!".charCodeAt(12)));

// check unicode
void ("hello\u000B\u000C\u0020\u00A0world!".charCodeAt(8) === 160);

void ("hello\uD834\uDF06world!".charCodeAt(6) === 57094);

void ("hell\u006F\u006F w\u006F\u006Frld!".charCodeAt(8) === 111);

void (isNaN("\u00A9\u006F".charCodeAt(2)));

// check negative
void (isNaN("hello world!".charCodeAt(-1)));

void (isNaN("hello world!".charCodeAt(-9999999)));

void ("hello world!".charCodeAt(-0) === 104);

// check undefined
void ("hello world!".charCodeAt(undefined) === 104);

// check booleans
void ("hello world!".charCodeAt(true) === 101);

void ("hello world!".charCodeAt(false) === 104);

// check index above uint32_t
void (isNaN("hello world!".charCodeAt(4294967299)));

// check coercible - undefined
try {
  void (isNaN(String.prototype.charCodeAt.call(undefined)));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  void (isNaN(String.prototype.charCodeAt.call(null, 0)));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.charCodeAt.call(true, 1) === 114);
void (String.prototype.charCodeAt.call(true) === 116);

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.charCodeAt.call(test_object, 1) === 111);

// check coercible - Number
void (String.prototype.charCodeAt.call(123, 2) === 51);
