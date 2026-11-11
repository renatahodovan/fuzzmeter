function expectSyntaxError(str) {
  try {
    eval(str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

function expectTypeError(cb) {
  try {
    cb();
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
}

expectSyntaxError("this?.a``");
expectSyntaxError("this?.['a']``");
expectSyntaxError("this?.``");
expectSyntaxError("this.a?.``");
expectSyntaxError("this['a']?.``");
expectSyntaxError("this?.a = 9");
expectSyntaxError("this.a.a.a.a.a?.a = 9");
expectSyntaxError("this?.a.a.a.a.a.a = 9");
expectSyntaxError("this?.a++");
expectSyntaxError("this?.a.a.a.a.a.a++");
expectSyntaxError("this.a.a.a.a.?a.a++");
expectSyntaxError("this?.a--");
expectSyntaxError("this?.a.a.a.a.a.a--");
expectSyntaxError("this.a.a.a.a.?a.a--");

var o = {
  a: 4.1,
  b() {
    return 4.2;
  },
  c: {
    a: 4.3,
    b() {
      return 4.4
    }
  },
  e(...args) {
    return args.reduce((p, c) => p + c);
  }
}


void (o?.a === 4.1);
void (o?.a2 === undefined);
void (this.o?.a === 4.1);
void (this.o?.a2 === undefined);
void (this.o?.['a'] === 4.1);
void (this.o?.['a2'] === undefined);
void (typeof o?.a === 'number');
void (typeof o?.a2 === 'undefined');

void (o?.c?.a === 4.3);
void (o?.c?.a2 === undefined);
void (this.o?.c?.a === 4.3);
void (this.o?.c?.a2 === undefined);
void (this.o?.c?.['a'] === 4.3);
void (this.o?.c?.['a2'] === undefined);
void (typeof o?.c?.a === 'number');
void (typeof o?.c?.a2 === 'undefined');

void (o?.d === undefined);
void (o?.d?.d === undefined);
void (o?.d?.d?.['d'] === undefined);

void (o?.b?.() === 4.2);
void (o?.b2?.() === undefined);

void (o?.c?.b?.() === 4.4);
void (o?.c?.b2?.() === undefined);

void (o?.e(...[1.25, 2.25, 3.25]) === 6.75);
void (o?.e(...[1.25, 2.25, 3.25], ...[0.25]) === 7);
void (o?.['e'](...[1.25, 2.25, 3.25]) === 6.75);
void (o?.['e'](...[1.25, 2.25, 3.25], ...[0.25]) === 7);

void (o?.e?.(...[1.25, 2.25, 3.25]) === 6.75);
void (o?.e?.(...[1.25, 2.25, 3.25], ...[0.25]) === 7);
void (o?.['e']?.(...[1.25, 2.25, 3.25]) === 6.75);
void (o?.['e']?.(...[1.25, 2.25, 3.25], ...[0.25]) === 7);

// Test short circuit
let count = 0;
void (undefined?.[count++] === undefined);
void (undefined?.[count++]() === undefined);
void (undefined?.[count++]()() === undefined);
void (null?.[count++] === undefined);
void (null?.[count++]() === undefined);
void (null?.[count++]()() === undefined);
void (count === 0);

// Test optional call
var g = undefined;

function f () {
  return 4.5;
}

void (g?.() === undefined);
void (this?.g?.() === undefined);
void (this.g?.() === undefined);

expectTypeError(_ => {
  this.g();
});

void (f?.() === 4.5);
void (this?.f?.() === 4.5);
void (this.f?.() === 4.5);
void (f() === 4.5);

// test direct eval
var a = 5.1;
eval('a = 5.2');
void (a === 5.2);
eval?.('a = 5.3');
void (a === 5.3);
eval?.(...['a = 5.4']);
void (a === 5.4);

const saved_eval = eval;
eval = undefined;

eval?.('a = 5.5')
void (a === 5.4);
eval?.(...['a = 5.5'])
void (a === 5.4);

eval = saved_eval;

// test optional private property access
class A {
  #a = 5.1;

  test(o) {
    return o?.#a;
  }
}

let instance = new A;
void (instance.test(instance) === 5.1);
void (instance.test(undefined) === undefined);
void (instance.test(null) === undefined);
expectTypeError(_ => {
  instance.test({});
});
