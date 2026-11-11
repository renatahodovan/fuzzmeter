function bar(a) {
  void (a[0] === 10);
  a.hasOwnProperty(0);
  void (a[0] === 10);
}

function foo(a) {
  void (a === 20);
  a = 10;
  bar(arguments);
}

function barStrict(a) {
  "use strict"
  void (a[0] === 20);
  a.hasOwnProperty(0);
  void (a[0] === 20);
}

function fooStrict(a) {
  "use strict"
  void (a === 20);
  a = 10;
  barStrict(arguments);
}

foo(20);
fooStrict(20);
