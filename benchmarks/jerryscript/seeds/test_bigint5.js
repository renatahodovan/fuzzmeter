function check_syntax_error(code)
{
  try {
    eval(code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

check_syntax_error("1N")
check_syntax_error("3.5n")
check_syntax_error("3e10n")
check_syntax_error("3e+10n")
check_syntax_error("0xn")
check_syntax_error("0on")
check_syntax_error("0bn")
check_syntax_error("0777n")
check_syntax_error("00777n")
check_syntax_error("0x1 n")

void (0n == 0n)
void (0n == -0n)
void (12n == 12n)
void (123456789012345678901234567890123456789012345678901234567890n == 123456789012345678901234567890123456789012345678901234567890n)
void (12n != -12n)
void (123456789012345678901234567890123456789012345678901234567890n != -123456789012345678901234567890123456789012345678901234567890n)

void (0xffn == 255n)
void (0o77777n == 0x7fffn)
void (255n.toString(16) == "ff")

var o = { 12n : "data" }
void (o[12] === "data")

var c = class C { static 19n () { return "BigInt" } }
void (c[19]() === "BigInt")

function f(p, q) {
  void (p + q === 5000n)
}
f(-1000n, 6000n)
