class M {
  constructor() {
    this._x = 45;
  }

  get foo() {
    return this._x;
  }
}

class N extends M {
  constructor(x = () => super.foo) {
    super();
    void (x() === 45);
  }

  x(x = () => super.foo) {
    return x();
  }
}

void (new N().x() === 45);
