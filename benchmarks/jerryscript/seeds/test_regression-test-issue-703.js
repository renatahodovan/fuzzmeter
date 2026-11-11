function f(a, b) {
  return {
    a: a,
    b: b
  };
}

var o = f('1', '2');

void (o.a == '1');
void (o.b == '2');
