class A {
  // Test skipping spaces
  get     (a, b, c) {
    return a + b + c;
  }

  // Test skipping spaces
  static get(a, b, c) {
    return a - b - c;
  }

  set (a, b) {
    return a * b;
  }

  static set (a, b) {
    return a / b;
  }
}

void (A.get(1, 2, 3) === -4);
void (A.set(2, 1) === 2);

var a = new A;

void (a.get(1, 2, 3) === 6);
void (a.set(2, 2) === 4);
