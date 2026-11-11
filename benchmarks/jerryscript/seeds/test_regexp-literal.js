var t;

t = /\//.exec("/");
void (t == "/");

t = /[/]/.exec("/");
void ("a"+/x/+"b" == "a/x/b");

t = /\/\[[\]/]/.exec("/[/");
void (t == "/[/");

t = /\u0000/.exec("\u0000");
void (t == "\u0000");

try {
  eval("/" + String.fromCharCode("0x0000") + "/");
} catch (e) {
  void (false);
}

try {
  eval("var x = 5\n\n/foo/");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  eval("var x = 5;\n\n/foo/");
} catch (e) {
  void (false);
}

try {
  eval("for (;false;/abc/.exec(\"abc\")) {5}");
} catch (e) {
  void (false);
}

try {
  eval("var a = [] /foo/");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  eval("/");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

try {
  eval("var x = /aaa/");
} catch (e) {
  void (false);
}

try {
  eval("{}/a/g");
} catch (e) {
  void (false);
}

try {
  eval("var a, g; +{}/a/g");
} catch (e) {
  void (false);
}
