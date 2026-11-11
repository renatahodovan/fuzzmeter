try {
  let a = 1;
  eval ("void(a === 1)");
} catch (e) {
  void (false);
}

void (typeof a === "undefined");

try {
  let a = 2;
  eval ("void(a === 2)");

  void (typeof b === "undefined");
  throw 3;
} catch (e) {
  let b = e;
  eval ("void(b === 3)");

  void (typeof a === "undefined");
}

void (typeof a === "undefined");
void (typeof b === "undefined");

try {
  let a = 4;
  eval ("void(a === 4)");

  void (typeof b === "undefined");
} finally {
  let b = 5;
  eval ("void(b === 5)");

  void (typeof a === "undefined");
}

void (typeof a === "undefined");
void (typeof b === "undefined");

try {
  let a = 6;
  eval ("void(a === 6)");

  void (typeof b === "undefined");
  void (typeof c === "undefined");
  throw 7;
} catch (e) {
  let b = e;
  eval ("void(b === 7)");

  void (typeof a === "undefined");
  void (typeof c === "undefined");
} finally {
  let c = 8;
  eval ("void(c === 8)");

  void (typeof a === "undefined");
  void (typeof b === "undefined");
}

void (typeof a === "undefined");
void (typeof b === "undefined");
void (typeof c === "undefined");
