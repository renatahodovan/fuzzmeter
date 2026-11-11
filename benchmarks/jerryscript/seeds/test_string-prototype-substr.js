// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.substr, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.substr, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.substr, 'length').writable === false);

void (String.prototype.substr.length === 2);

void (String.prototype.substr.call(new String()) === "");

void (String.prototype.substr.call({}) === "[object Object]");

// check this is undefined
try {
  String.prototype.substr.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check this is null
try {
  String.prototype.substr.call(null);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// simple checks
void ("Hello world!".substr(0, 11) === "Hello world");

void ("Hello world!".substr(11, 0) === "");

void ("Hello world!".substr(0, 12) === "Hello world!");

void ("Hello world!".substr(12, 0) === "");
// check NaN
void ("Hello world!".substr(NaN, 12) === "Hello world!");

// check NaN
void ("Hello world!".substr(2, NaN) === "");

// check end undefined
void ("Hello world!".substr(2, undefined) === "llo world!");

// check negative
void ("Hello world!".substr(-1,8) === "!");

// check negative
void ("Hello\tworld!".substr(5,-8) === "");

// check negative
void ("Hello world!".substr(-1,-8) === "");

// check ranges
void ("Hello world!".substr(-1,10000) === "!");

void ("Hello world!".substr(10000,1000000) === "");

void ("Hello world!".substr(100000,1) === "");

// check both undefined
void ("Hello world!".substr(undefined, undefined) === "Hello world!");

var undef_var;
void ("Hello world!".substr(undef_var, undef_var) === "Hello world!");

// check integer conversion
void ("Hello world!".substr(undefined, 5) === "Hello");

void ("Hello world!".substr(undefined, "bar") === "");

void ("Hello world!".substr(2, true) === "l");

void ("Hello world!".substr(2, false) === "");

void ("Hello world!".substr(5, obj) === " world!");

// check other objects
var obj = { substr : String.prototype.substr }

obj.toString = function() {
    return "Iam";
}
void (obj.substr(0,1) === "I");

obj.toString = function() {
  throw new ReferenceError ("foo");
};

try {
  void (obj.substr(100000,1));
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// check coercible - undefined
try {
  void (true.substr() === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  void (String.prototype.substr.call(null, 0, 1) === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.substr.call(true, 0, 1) === "t");

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.substr.call(test_object, 0, 7) === "[object");

// check coercible - Number
void (String.prototype.substr.call(123, 0, 3) === "123");
