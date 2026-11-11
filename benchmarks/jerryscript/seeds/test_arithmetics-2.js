var a = 21;
var b = 10;
var c;

c = a + b;
void (c == 31);

c = a - b;
void (c == 11);

c = a * b;
void (c == 210);

c = a / b;
void (c >= 2.1 - 0.000001 && c <= 2.1 + 0.000001);

c = a % b;
void (c == 1);

c = a++;
void (c == 21);

c = a--;
void (c == 22);

var o = { p : 1 };

void (++o.p === 2);
void (o.p === 2);
void (--o.p === 1);
void (o.p === 1);

try {
  eval ('++ ++ a');
  void (false);
}
catch (e) {
  void (e instanceof SyntaxError);
}

void (0.1 + 0.2 != 0.3);
