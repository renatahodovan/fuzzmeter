void (Object.is(2, "foo") === false);
void (Object.is(null, 2) === false);

var x;
void (Object.is(x, 2) === false);

void (Object.is(null, null) === true);

void (Object.is(2, 8) === false);
void (Object.is(8, 8) === true);

void (Object.is(3.14, 6.28) === false);
void (Object.is(3.14, 3.14) === true);

void (Object.is('foo', 'foo') === true);
void (Object.is('foo', 'bar') === false);
void (Object.is(new String('foo'), 'foo') === false);

void (Object.is([], []) === false);

void (Object.is(true, true) === true);
void (Object.is(false, false) === true);
void (Object.is(true, false) === false);
void (Object.is(false, true) === false);
void (Object.is("", false) === false);
void (Object.is(0, false) === false);

sym1 = Symbol.for('foo');
sym2 = Symbol.for('foo');
void (Object.is(sym1, sym2) === true);
void (Object.is(Symbol('foo'), Symbol('foo')) === false);

var foo = { a: 1 };
var bar = { a: 1 };
var zoo = foo;
void (Object.is(foo, foo) === true);
void (Object.is(foo, bar) === false);
void (Object.is(foo, zoo) === true);

// Special Cases
void (Object.is(+0, -0) === false);
void (Object.is(+0, 0) === true);
void (Object.is(-0, -0) === true);
void (Object.is(-0, 0) === false);
void (Object.is(NaN, 0/0) === true);
