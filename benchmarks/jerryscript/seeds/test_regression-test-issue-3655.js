let str = 'for (let i of id_36) function testcase() { testcase';

try {
  eval (str);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
