var src = "function $() { return $ ? $ : $ * $++() } switch ($) {}";

try {
  eval (src);
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}
