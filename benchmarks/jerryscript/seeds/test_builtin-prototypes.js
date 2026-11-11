void (Object.prototype.toString.call (String.prototype) === '[object String]');
void (String.prototype.toString() === "");

void (Object.prototype.toString.call (Boolean.prototype) === '[object Boolean]');
void (Boolean.prototype.valueOf() === false);

void (Object.prototype.toString.call (Number.prototype) === '[object Number]');
void (Number.prototype.valueOf() === 0);

var prototypes = [
    Date.prototype,
    RegExp.prototype,
    Error.prototype,
    EvalError.prototype,
    RangeError.prototype,
    ReferenceError.prototype,
    SyntaxError.prototype,
    TypeError.prototype,
    URIError.prototype
  ]

for (proto of prototypes) {
  void (Object.prototype.toString.call (proto) === '[object Object]');
}

try {
  Date.prototype.valueOf();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype.exec("");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype.compile("a", "u");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (RegExp.prototype.source === '(?:)');
void (RegExp.prototype.global === undefined);
void (RegExp.prototype.ignoreCase === undefined);
void (RegExp.prototype.multiline === undefined);
void (RegExp.prototype.sticky === undefined);
void (RegExp.prototype.unicode === undefined);
void (RegExp.prototype.dotAll === undefined);
void (RegExp.prototype.flags === '');
