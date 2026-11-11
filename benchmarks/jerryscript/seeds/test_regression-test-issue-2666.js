class C {
  static D () {
    return 5;
  }
}

class D extends C {}

void (D.D () === 5);
