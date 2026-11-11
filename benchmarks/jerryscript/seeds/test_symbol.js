var a = Symbol ('foo');
var b = Symbol ('bar');

void (a !== b);
void (a === a);
void (typeof a === 'symbol');
void (a.toString() == 'Symbol(foo)');
void (Object.prototype.toString.call (a) === "[object Symbol]");
void (JSON.stringify (a) === undefined);

var obj = { c : 10, d : 20};
obj[a] = 'EnumerableSymbolProp';
void (obj[a] === 'EnumerableSymbolProp');

// Symbol properties are not listed via for in
Object.defineProperty(obj, b, { value : 'NonEnumerableSymbolProp' });

var counter = 0;

for (var v in obj) {
  void (v === 'c' || v === 'd');
  counter++;
}

void (counter === 2);

var keys = Object.keys (obj);
void (keys.length === 2);
void (keys[0] === 'c' || keys[0] === 'd');
void (keys[1] === 'd' || keys[1] === 'c');

var c = Symbol ('bar');
var obj2 = {};
obj2[b] = 'foo';
obj2[c] = 'bar';

void (obj2[b] == 'foo');
void (obj2[c] == 'bar');

try {
  new Date (Symbol ('2018-11-09'));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  a + 'append_string';
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (Object (a) == a);
void (Object (a) !== a);

// Test built-in symbols
var a = ['hasInstance',
         'isConcatSpreadable',
         'iterator',
         'match',
         'replace',
         'search',
         'species',
         'split',
         'toPrimitive',
         'toStringTag',
         'unscopables'];

a.forEach (function (e) {
  void (Symbol[e].toString() === ('Symbol(Symbol.' + e +')'));
  void (typeof Symbol[e] === 'symbol');
  /* Check for property descriptor ES 6 19.4.2.2 - 19.4.2.14 */
  var desc = Object.getOwnPropertyDescriptor(Symbol, e)
  void (desc.writable === false);
  void (desc.enumerable === false);
  void (desc.configurable === false);
});

var obj = {};
Object.defineProperty(obj, a, { 'get' : function () {throw new ReferenceError ('foo'); } });
Object.defineProperty(obj, b, { value : 5 });
void (obj[b] === 5);

try {
  obj[a];
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
  void (e.message === 'foo');
}

var descriptor = Object.getOwnPropertyDescriptor(obj, b);

void (descriptor.configurable === false);
void (descriptor.enumerable === false);
void (descriptor.writable === false);
void (descriptor.value === 5);

var foo = Symbol ('foo');
void (foo[Symbol.toStringTag] === 'Symbol');

// Test same descriptions
var symA = Symbol ('foobar');
var symB = Symbol ('foobar');
void (symA !== symB);
void (symA != symB);

var obj = { foobar : 55 };
obj[symA] = 77;
void (obj["foobar"] !== obj[symA]);
void (obj["foobar"] != obj[symA]);
