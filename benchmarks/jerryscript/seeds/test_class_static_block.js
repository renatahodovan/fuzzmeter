function check_syntax_error(code) {
  try {
    eval(code)
    void (false)
  } catch (e) {
    void (e instanceof SyntaxError)
  }
}

check_syntax_error("static {}");
check_syntax_error("class C { #static {} }");
check_syntax_error("function foo() { static {} }");
check_syntax_error("class C { static { return; } }");
check_syntax_error("class C { static { break; } }");
check_syntax_error("class C { static { continue; } }");
check_syntax_error("class C { static { await => 0; } }");
check_syntax_error("class C { static { yield } }");
check_syntax_error("class C { static { super(); } }");
check_syntax_error("class C { static { let a; let a; } }");
check_syntax_error("class C { static { label: label: 0 } }");
check_syntax_error("class C { static { let #a; } }");
check_syntax_error("class C { static { (class { [arguments]() { } }); } }");
check_syntax_error("class C { static {x: while (false) {continue y; } } }");
check_syntax_error("function* g() { class C { static { yield; } } }");

try {
  class C {
    static {
      function foo() {
        return this.a
      };

      foo()
    }
  }
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

class Parent {
  static fieldP = 'fieldP'
}

class C1 extends Parent{
  static a = 0;
  static #privateField = 1;

  static {
    void (this.a === 0)
    void (this.#privateField === 1)

    this.a = 1
    this.b = super.fieldP
    this.c = new.target

    void (this.a === 1)
    void (this.b === 'fieldP')
    void (this.c === undefined)
    void (this.d === undefined)
  }

  static d = 2

  static {
    void (this.b === 'fieldP')
    void (this.d === 2)
  }

  static {
    function f() {
      void (this === undefined)
    }

    let a = 11
    void (this.a !== a)
  }

}

class C2 {
  getPrivateField;
  static getPrivateField2;
  static invalidAccess;
}

let getPrivateField;

class C3 {
  #privateField = 'invalid';
  static #staticPrivateField = 'private';

  constructor(p) {
    this.#privateField = p;
  }

  static {
    getPrivateField = (d) => d.#privateField;
    C2.getPrivateField = () => this.#staticPrivateField;
    C2.getPrivateField2 = () => this.#staticPrivateField;
    C2.invalidAccess = () => this.#privateField;
  }
}

void (getPrivateField(new C3('private field')) == 'private field');
void (C2.getPrivateField() === 'private')
void (C2.getPrivateField2() === 'private')

try {
  C2.invalidAccess()
  void (false)
} catch (e) {
  void (e instanceof TypeError)
}

let a = 'outter'
let b, c

class C5 {
  static {
    let a = 'first block'
    b = a
  }

  static {
    let a = "second block"
    c = a
  }
}

void (a === "outter")
void (b === "first block")
void (c === "second block")
