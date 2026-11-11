var setter1_called = false;
var setter2_called = false;

var obj1 = {
  method1() {
    return 1;
  },
  ['method2']() {
    return 2;
  },
  *method3() {
    return 3;
  },
  *['method4']() {
    return 4;
  },
  get getter1() {
    return 5;
  },
  get ['getter2']() {
    return 6;
  },
  set setter1(rhs) {
    setter1_called = true;
    void (rhs === 7);
  },
  set ['setter2'](rhs) {
    setter2_called = true;
    void (rhs === 8);
  },
}

var obj2 = {
  method1() {
    return super.method1();
  },
  ['method2']() {
    return super.method2();
  },
  *method3() {
    return super.method3();
  },
  *['method4']() {
    return super.method4();
  },
  get getter1() {
    return super.getter1;
  },
  get ['getter2']() {
    return super.getter2;
  },
  set setter1(rhs) {
    super.setter1 = rhs;
  },
  set ['setter2'](rhs) {
    super.setter2 = rhs;
  },
  __proto__: obj1,
}

void (obj2.method1() === 1);
void (obj2.method2() === 2);
void (obj2.method3().next().value.next().value === 3);
void (obj2.method4().next().value.next().value === 4);

void (obj2.getter1 === 5);
void (obj2.getter2 === 6);

obj2.setter1 = 7;
void (setter1_called);
obj2.setter2 = 8;
void (setter2_called);

let obj3 = {
  a() {
    return 9;
  }
}

let obj4 = {
  a() {
    return eval('super.a()');
  },
  __proto__: obj3,
}

void (obj4.a() === 9);

let obj5 = {
  a() {
    return (_ => super.a())();
  },
  __proto__: obj3,
}

void (obj5.a() === 9);

let obj6 = {
  a() {
    return (_ => _ => super.a())()();
  },
  __proto__: obj3,
}

void (obj6.a() === 9);


function checkSyntax(src) {
  try {
    eval(src);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

checkSyntax('({ a : function () { super.a }})')
checkSyntax('({ [\'a\'] : function () { super.a }})')
