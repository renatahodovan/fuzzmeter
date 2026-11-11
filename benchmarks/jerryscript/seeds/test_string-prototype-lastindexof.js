// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.lastIndexOf, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.lastIndexOf, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.lastIndexOf, 'length').writable === false);

void (String.prototype.lastIndexOf.length === 1);

// simple checks
void ("Hello welcome, welcome to the universe.".lastIndexOf("welcome") === 15);

void ("Hello world, welcome to the universe.".lastIndexOf("Hello world, welcome to the universe.") === 0);

void ("Hello welcome, welcome to the universe.".lastIndexOf("welcome", 5) === -1);

void ("Hello welcome, welcome to the universe.".lastIndexOf("welcome", -100) == -1);

void ("Hello welcome, welcome to the universe.".lastIndexOf("welcome", 15) === 15);

void ("Hello welcome, welcome to the universe o.".lastIndexOf("o", 10) === 10);

void ("Hello welcome, welcome to the universe o.".lastIndexOf("o", 25) === 24);

void ("Helloooo woooorld".lastIndexOf("oooo", 6) === 4);

// check utf8 strings
void ("\uFFA2".lastIndexOf("\uFFA2") === 0);

void ("\uFFA2".lastIndexOf("A") === -1);

void ("w2\uFFA2 A".lastIndexOf("A") === 4);

void ("w2\u1D306A".indexOf("A") === 4);

void ("\u0070A".lastIndexOf("A") === 1);

void ("\u8000A".lastIndexOf("A") === 1);

void ("\u0080\u0080\u0980\u1080A".lastIndexOf("A") === 4);

void ("\u0080\u0980\u1080A\u0080\u0080\u0980\u1080".lastIndexOf("A", 4) === 3);

void ("\u0080\u0080\u0980\u1080A\u0980AA\u0980A".lastIndexOf("A\u0980A") === 7);

void ("\u0080\u0080\u0980\u1080A\u0980AA\u0980A".lastIndexOf("A\u0980A", 4) === 4);

void ("\uD834\uDF06".lastIndexOf("\uDF06") === 1);

void ("\uD834\uDF06w2\u1D306D\uDF06w2\u1D306D".lastIndexOf("D") === 12);

void ("\ud800\dc00\ud800\dc00".lastIndexOf("\dc00") === 6);

// check empty string
void (String.prototype.lastIndexOf.call(new String()) === -1);

void (String.prototype.lastIndexOf.call("Hello world, welcome to the universe.","") === 37);

void (String.prototype.lastIndexOf.call("","") === 0);

// check NaN
void ("Hello world, welcome to the universe.".lastIndexOf(NaN) === -1);

void ("Hello world, welcome to the universe.".lastIndexOf("o", NaN) === 22);

// check Object
void (String.prototype.lastIndexOf.call({}) === -1);

// check +-Inf
void ("hello world!".lastIndexOf("world", -Infinity) === -1);

void ("hello world!".lastIndexOf("world", Infinity) === 6);

// check numbers
void ("hello world!".lastIndexOf(-1) === -1);

void ("hello 0 world!".lastIndexOf(-0) === 6);

// check undefined
void ("hello world!".lastIndexOf(undefined) === -1);

var undefined_var;
void ("Hello world, welcome to the universe.".lastIndexOf("welcome", undefined_var) === 13);

// check booleans
void ("true".lastIndexOf(true, false) === 0);

// check coercible - undefined
try {
  String.prototype.lastIndexOf.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  String.prototype.lastIndexOf.call(null);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.lastIndexOf.call(true, "e") === 3);
void (String.prototype.lastIndexOf.call(false, "e") === 4);

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.lastIndexOf.call(test_object, "Obj") === 8);

// check coercible - Number
void (String.prototype.lastIndexOf.call(123, "2") === 1);
