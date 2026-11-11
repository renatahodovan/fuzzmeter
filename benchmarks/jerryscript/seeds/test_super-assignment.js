var setterCalled = false;

class Base {
  func () {
    return 5;
  }
  funcArrow () {
    return () => 5;
  }
  ["com" + "puted"] () {
    return 10;
  }
  get getter () {
    return 6;
  }
  set setter (a) {
    setterCalled = true;
  }
  getSuperValueOf() {
    return super.valueOf;
  }
}

class Derived extends Base {
  func () {
    return super.func();
  }
  funcArrow () {
    return () => super.func();
  }
  ["com" + "puted"] () {
    return super["com" + "puted"]();
  }
  get getter () {
    return super.getter;
  }
  set setter (a) {
    super.setter = a;
  }
  deleteSuperReference () {
    delete super.a;
  }
}

var derived = new Derived;
var base = new Base;

void (derived.func() === 5);
void (derived.funcArrow()() === 5);
void (derived.computed() === 10);
void (derived.getter === 6);
derived.setter = 7;
void (setterCalled === true);
void (base.getSuperValueOf() === Object.prototype.valueOf);

try {
  derived.deleteSuperReference();
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
