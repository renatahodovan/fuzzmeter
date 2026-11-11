function f_simple () {
}

function f_strict () {
  "use strict";
}

try {
  Function.prototype["arguments"];
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (f_simple["arguments"] === null);

try {
  f_strict["arguments"];
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

let desc = Object.getOwnPropertyDescriptor(f_simple, "arguments");
void (desc.value === null);
void (desc.writable === false);
void (desc.enumerable === false);
void (desc.configurable === false);
void (Object.getOwnPropertyDescriptor(f_strict, "arguments") === undefined);

try {
  Function.prototype["caller"];
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (f_simple["caller"] === undefined);

try {
  f_strict["caller"];
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

desc = Object.getOwnPropertyDescriptor(f_simple, "caller");
void (desc.value === undefined);
void (desc.writable === false);
void (desc.enumerable === false);
void (desc.configurable === false);
void (Object.getOwnPropertyDescriptor(f_strict, "arguments") === undefined);
