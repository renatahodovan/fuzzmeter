try {
  String.prototype[Symbol.iterator].call(undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  String.prototype[Symbol.iterator].call(Symbol('foo'));
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var str = 'foobar';
var iterator = str[Symbol.iterator]();

try {
  iterator.next.call(5);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  iterator.next.call({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var str = 'Example string.';
var expected = ['E', 'x', 'a', 'm', 'p', 'l', 'e', ' ', 's', 't', 'r', 'i', 'n', 'g', '.'];

var iterator = str[Symbol.iterator]();
var next = iterator.next();
var idx = 0;

while (!next.done) {
  void (next.value === expected[idx++]);
  void (next.done === false);
  next = iterator.next();
}

void (next.value === undefined);

var str = '^o𓙦һR񼴆]ŭ媖?᯾豼עW򏋁';
var expected = ['^', 'o', '𓙦', 'һ', 'R', '񼴆', ']', 'ŭ', '媖', '?', '᯾', '豼', 'ע', 'W', '򏋁'];

iterator = str[Symbol.iterator]();
next = iterator.next();
idx = 0;

while (!next.done) {
  void (next.value === expected[idx++]);
  void (next.done === false);
  next = iterator.next();
}

void (next.value === undefined);

void (iterator.toString() === '[object String Iterator]');
void (iterator[Symbol.toStringTag] === 'String Iterator');

iterator = (' '.repeat(80000))[Symbol.iterator]();
next = iterator.next();
idx = 0;

while (!next.done) {
  void (next.value === ' ');
  void (next.done === false);
  next = iterator.next();
  idx++;
}
void (idx == 80000);
