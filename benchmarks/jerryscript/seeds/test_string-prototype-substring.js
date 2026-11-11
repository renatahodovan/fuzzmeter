// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.substring, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.substring, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.substring, 'length').writable === false);

void (String.prototype.substring.length === 2);

void (String.prototype.substring.call(new String()) === "");

void (String.prototype.substring.call({}) === "[object Object]");

// check this is undefined
try {
  String.prototype.substring.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check this is null
try {
  String.prototype.substring.call(null);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// simple checks
void ("hello world!".substring(0, 11) === "hello world");

void ("hello world!".substring(11, 0) === "hello world");

void ("hello world!".substring(0, 12) === "hello world!");

void ("hello world!".substring(12, 0) === "hello world!");

// check NaN
void ("hello world!".substring(NaN, 12) === "hello world!");

// check NaN
void ("hello world!".substring(2, NaN) === "he");

// check end undefined
void ("hello world!".substring(2, undefined) === "llo world!");

// check negative
void ("hello world!".substring(-1,8) === "hello wo");

// check negative
void ("hello\tworld!".substring(5,-8) === "hello");

// check negative
void ("hello world!".substring(-1,-8) === "");

// check ranges
void ("hello world!".substring(-1,10000) === "hello world!");

void ("hello world!".substring(10000,1000000) === "");

void ("hello world!".substring(100000,1) === "ello world!");

// check both undefined
void ("hello world!".substring(undefined, undefined) === "hello world!");

var undef_var;
void ("hello world!".substring(undef_var, undef_var) === "hello world!");

// check integer conversion
void ("hello world!".substring(undefined, 5) === "hello");

void ("hello world!".substring(undefined, "bar") === "");

void ("hello world!".substring(2, true) === "e");

void ("hello world!".substring(2, false) === "he");

void ("hello world!".substring(5, obj) === " world!");

// check other objects
var obj = { substring : String.prototype.substring }

obj.toString = function() {
    return "Iam";
}
void (obj.substring(100000,1) === "am");

obj.toString = function() {
  throw new ReferenceError ("foo");
};

try {
  void (obj.substring(100000,1));
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// check coercible - undefined
try {
  void (true.substring() === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  void (String.prototype.substring.call(null, 0, 1) === "");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.substring.call(true, 0, 1) === "t");

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.substring.call(test_object, 0, 7) === "[object");

// check coercible - Number
void (String.prototype.substring.call(123, 0, 3) === "123");
