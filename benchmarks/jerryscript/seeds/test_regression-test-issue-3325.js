var text = 'x';
void (text.charAt(0) === "x");
void (text.charAt(-0.1) === "x");
void (text.charAt(-0.5) === "x");
void (text.charAt(-0.9) === "x");
void (text.charAt(0.85) === "x");

void (text.charAt(-0.5) !== "");
void (text.charAt(0.85) !== "");
