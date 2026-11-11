"use strict"
try {
  eval("var $ = function yield() {}");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
