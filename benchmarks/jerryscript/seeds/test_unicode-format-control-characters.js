function checkSyntax (str) {
  try {
    eval (str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

// Only \u200C-Zero width non-joiner, and \u200D-Zero width joiner are allowed

checkSyntax ("_\u200b\u200d");
checkSyntax ("_\u200c\u200e");

var _\u200c\u200d = 5;

void (_\u200c\u200d === 5);
