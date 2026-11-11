var expr = "Dummy value";

var f = function expr() {
  void (expr === f);
  expr = 6;
  void (expr === f);
  void (!(delete expr));
  void (expr === f);
}

f();

f = function expr() {
  void (expr === undefined);
  var expr = 6;
  void (expr === 6);
}

f();

var f = function expr() {
  void (expr === f);
  eval("var expr = 8");
  void (expr === 8);
}

f();

var f = function expr(i) {
  void (expr === f);

  if (i > 0) {
    expr(i - 1);
  }
}

f(10);
