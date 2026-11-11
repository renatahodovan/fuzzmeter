try {
  Symbol.for (Symbol('foo'));
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

var a = Symbol.for ('foo');
var b = Symbol.for ('foo');

void (a === b);
void (a == b);

void (Symbol.keyFor (a) === 'foo');
void (Symbol.keyFor (b) === 'foo');

// Test non-string arguments
var c = Symbol.for (5);
var d = Symbol.for (5.58);
var e = Symbol.for ({});

void (Symbol.keyFor (c) === '5');
void (Symbol.keyFor (d) === '5.58');
void (Symbol.keyFor (e) === '[object Object]');

// Test global symbol table
var array = [];
for (var i = 0; i < 15; i++) {
  array[i] = Symbol.for ('foo' + i);

  for (var j = 0; j < i; j++) {
    void (array[j] !== array[i]);
  }
}

try {
  Symbol.keyFor ('NonSymbolValue');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

for (var i = 0; i < 15; i++) {
  void (Symbol.keyFor (array[i]) === ('foo' + i));
}
