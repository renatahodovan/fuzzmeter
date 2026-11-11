class Simple {
  constructor () {
    void (new.target === Simple);
    this.called = 0;
  }

  get getter () {
    this.called++;
    return new.target;
  }

  set setter (val) {
    void (new.target === undefined);
    this.called++;
  }
}

var smp = new Simple ();
void (smp.getter === undefined);
void (smp.called === 1);
smp.setter = -1;
void (smp.called === 2);

class BaseA {
  constructor () {
    void (new.target === SubA);
  }
}

class SubA extends BaseA {
  constructor () {
    super ();
    void (new.target === SubA);
  }
}

new SubA ();

/* TODO: enable if there is class name support. */
/*
class Named {
  constructor () {
    assert(new.target.name == "Named");
  }
}

new Named ();
*/
