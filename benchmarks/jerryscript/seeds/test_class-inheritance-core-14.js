class A {
  constructor () {
    this.a = 5;
  }

  f () {
    return 10;
  }

  super () {
    this.super = 10;
    return 15;
  }
}

class B extends A {
  constructor () {
    super ();
    void (super.f === A.prototype.f);
    super.f = 8;
    void (this.f === 8);
    void (super.f === A.prototype.f);

    void (this.a === 5);
    super.a = 10;
    void (this.a === 10);

    void (super.super () === 15);
    void (this.super === 10);
    super.super = 20;
    void (this.super === 20);
    void (super.super () === 15);
  }
}

var b = new B;
void (b.f === 8);
void (b.a === 10);
