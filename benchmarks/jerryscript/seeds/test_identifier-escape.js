function check_syntax_error (code) {
  try {
    eval(code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

eval("\u{000010C80}: break \ud803\udc80")
eval("\\u{10C80}: break \ud803\udc80")
eval("$\u{000010C80}$: break $\ud803\udc80$")
eval("$\\u{10C82}$: break $\ud803\udc82$")

void ("\u{000010C80}".length === 2)
void ("x\u{010C80}y".length === 4)
void ("\u{10C80}" === "\ud803\u{dc80}")
void ("\u{0}\x01" === "\u0000\u0001")

/* Surrogate pairs are not combined if they passed as \u sequences. */
check_syntax_error("\\u{10C80}: break \\ud803\\udc80");
