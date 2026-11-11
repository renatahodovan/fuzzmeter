function checkSyntax(str) {
  try {
    eval(str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

checkSyntax(`function a ([{ catch (e) {
  eval("var e");
} }])`);


checkSyntax(`function a ({
  catch (e) {
  eval("var e");
}})`);
