// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.indexOf, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.indexOf, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.indexOf, 'length').writable === false);

void (String.prototype.indexOf.length === 1);

void ("Hello world, welcome to the universe.".indexOf("welcome") === 13);

void ("Hello world, welcome to the universe.".indexOf("Hello world, welcome to the universe.") === 0);

void ("Hello world, welcome to the universe.".indexOf("welcome",10) == 13);

void ("Hello world, welcome to the universe.".indexOf("welcome",-100) == 13);

void ("Hello world, welcome to the universe.".indexOf("welcome", 15) === -1);

void ("Hello world, welcome to the universe.".indexOf("o", 15) === 17);

// check utf8 strings
void ("\uFFA2".indexOf("\uFFA2") === 0);

void ("\uFFA2".indexOf("A") === -1);

void ("w2\uFFA2A".indexOf("A") === 3);

void ("w2\u1D306A".indexOf("A") === 4);

void ("\uD834\uDF06".indexOf("\uDF06") === 1);

void ("\uD834\uDF06w2\u1D306D".indexOf("D") === 6);

void ("\ud800\dc00".indexOf("\dc00") === 1);

void ("\u8000\u0700\u8000\u8000A".indexOf("A", 3) === 4);

// check prefix search
void ("aaaabaaa".indexOf("aaaba") === 1);

// check empty string
void (String.prototype.indexOf.call(new String()) === -1);

void (String.prototype.indexOf.call("","") === 0);

// check NaN
void ("Hello world, welcome to the universe.".indexOf(NaN) === -1);

void ("Hello world, welcome to the universe.".indexOf("welcome",NaN) === 13);

// check Object
void (String.prototype.indexOf.call({}) === -1);

// check +-Inf
void ("hello world!".indexOf("world", -Infinity) === 6);

void ("hello world!".indexOf("world", Infinity) === -1);

// check numbers
void ("hello world!".indexOf(-1) === -1);

void ("hello 0 world!".indexOf(-0) === 6);

// check undefined
void ("hello world!".indexOf(undefined) === -1);

var undefined_var;
void ("Hello world, welcome to the universe.".indexOf("welcome", undefined_var) === 13);

// check booleans
void ("true".indexOf(true, false) === 0);

// check coercible - undefined
try {
  String.prototype.indexOf.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check coercible - null
try {
  String.prototype.indexOf.call(null);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check coercible - Boolean
void (String.prototype.indexOf.call(true, "e") === 3);
void (String.prototype.indexOf.call(false, "e") === 4);

// check coercible - Object
var test_object = {firstName:"John", lastName:"Doe"};
void (String.prototype.indexOf.call(test_object, "Obj") === 8);

// check coercible - Number
void (String.prototype.indexOf.call(123, "2") === 1);
