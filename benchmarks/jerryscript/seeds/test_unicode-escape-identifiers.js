var \u{102C0} = 2;
void (\u{102C0} === 2);

var o1 = { \u{102C0} : 3 };
void (o1['\ud800\udec0'] === 3);

var o2 = { '\ud800\udec0' : 4 };
void (o2.\u{102C0} === 4);

try {
  eval('var ⸯ');
  void (false);
} catch(e) {
  void (e instanceof SyntaxError);
}

var 𐋀 = 5;
void (𐋀 === 5);
