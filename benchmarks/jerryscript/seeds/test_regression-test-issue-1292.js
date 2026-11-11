(function nonStrictFuncExpr() {
  void (typeof nonStrictFuncExpr == "function");
  nonStrictFuncExpr = 123;
  void (typeof nonStrictFuncExpr == "function");
})();

(function strictFuncExpr() {
  "use strict";
  void (typeof strictFuncExpr == "function");
  try {
    strictFuncExpr = 123;
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
  void (typeof strictFuncExpr == "function");
})();
