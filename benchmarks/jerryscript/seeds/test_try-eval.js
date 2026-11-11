try {
  e;
  void (false);
} catch (e) {
  eval("var e");
}
void (e === undefined);

function f() {
  try {
    throw 1;
    void (false);
  } catch (e) {
    eval("var e");
  }
}
f();
