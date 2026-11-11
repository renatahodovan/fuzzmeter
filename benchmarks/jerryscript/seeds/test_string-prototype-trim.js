// check properties

function length_configurable()
{
  function is_es51() {
    return (typeof g === "function");
    { function g() {} }
  }
  return is_es51() ? false : true;
}

void (Object.getOwnPropertyDescriptor(String.prototype.trim, 'length').configurable === length_configurable());

void (Object.getOwnPropertyDescriptor(String.prototype.trim, 'length').enumerable === false);

void (Object.getOwnPropertyDescriptor(String.prototype.trim, 'length').writable === false);

void (String.prototype.trim.length === 0);

// check this value
void (String.prototype.trim.call(new String()) === "");

void (String.prototype.trim.call({}) === "[object Object]");

// check undefined
try {
  String.prototype.trim.call(undefined);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check null
try {
  String.prototype.trim.call(null);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// simple checks
void (" hello world".trim() === "hello world");

void ("hello world ".trim() === "hello world");

void ("    hello world   ".trim() === "hello world");

void ("\t  hello world\n".trim() === "hello world");

void ("\t\n  hello world\t \n ".trim() === "hello world");

void ("hello world\n   \t\t".trim() === "hello world");

void (" hello world \\ ".trim() === "hello world \\");

void ("**hello world**".trim() === "**hello world**");

void (" \t \n".trim() === "");

void ("          ".trim() === "");

void ("".trim() === "");

void ("\uf389".trim() === "\uf389");
void (String.prototype.trim.call('\uf389') === "\uf389");
void ("\u20291\u00D0".trim() === "1\u00D0");
void ("\u20291\u00A0".trim() === "1");

void ("\u0009\u000B\u000C\u0020\u00A01".trim() === "1");
void ("\u000A\u000D\u2028\u202911".trim() === "11");

void ("\u0009\u000B\u000C\u0020\u00A01\u0009\u000B\u000C\u0020\u00A0".trim() === "1");
void ("\u000A\u000D\u2028\u202911\u000A\u000D\u2028\u2029".trim() === "11");

void ("\u200B".trim() === '\u200B')
void ("\u200A".trim() === '')
void ("\u00A0".trim() === '')

var test = "  asd  ";
void (test.trimStart() === "asd  ")
void (test.trimStart().length === 5)
void (test.trimLeft() === "asd  ")
void (test.trimLeft().length === 5)
void (String.prototype.trimStart === String.prototype.trimLeft)

void (test.trimEnd() === "  asd")
void (test.trimEnd().length === 5)
void (test.trimRight() === "  asd")
void (test.trimRight().length === 5)
void (String.prototype.trimEnd === String.prototype.trimRight)

void (test.trim() === "asd")
void (test.trim().length === 3)
