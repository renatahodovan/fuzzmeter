function f () {
  RegExp("[\\s-a]", "u");
}

var arr = new Float64Array();
void (arr.reduceRight(SyntaxError, f, 'RegExp("[\\s-a]", "u"): ') === f);
