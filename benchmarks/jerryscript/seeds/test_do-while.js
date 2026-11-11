var a = 0;

do a++
while (false)

do { a++ } while (false)

try {
  eval("do a++ while (false)");
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
