function check_syntax_error(code)
{
  try {
    eval(code);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

check_syntax_error("try {} catch() {}");
check_syntax_error("try {} catch([a] {}");
check_syntax_error("try {} catch([a] = [1]) {}");
check_syntax_error("try {} catch({a} = {a:1}) {}");
check_syntax_error("try {} catch(a,) {}");
check_syntax_error("try {} catch(a) { function a() {} }");
check_syntax_error("try {} catch(a) { { function a() {} } function a() {} }");
check_syntax_error("try {} catch([a]) { var a }");
check_syntax_error("try {} catch([a]) { { var a } }");
check_syntax_error("try {} catch([a]) { function a() {} }");

try {
  throw [1,2]
  void (false)
} catch ([a, b]) {
  void (a === 1)
  void (b === 2)
}

try {
  throw { x:1, y:2 }
  void (false)
} catch ({x, 'y':b}) {
  void (x === 1)
  void (b === 2)
}

try {
  throw [1,2]
  void (false)
} catch ([a, b]) {
  eval("void(a === 1)")
  eval("void(b === 2)")
}

try {
  throw { x:1, y:2 }
  void (false)
} catch ({x, 'y':b}) {
  eval("void(x === 1)")
  eval("void(b === 2)")
}

try {
  try {
    throw []
    void (false)
  } catch ([a = b, b]) {
    void (false)
  }
} catch (e) {
  void (e instanceof ReferenceError)
}

try {
  throw [{a : 5}];
} catch([{a}]) {
  void (a === 5);
}

var catchReached = false;
try {
  throw [{}];
  void (false);
} catch([{}]) {
  catchReached = true;
}

void (catchReached);
