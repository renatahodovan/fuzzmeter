// Test %GeneratorPrototype%
(function () {
  function* generatorFn(){}
  var ownProto = Object.getPrototypeOf(generatorFn());
  var sharedProto = Object.getPrototypeOf(ownProto);

  void (ownProto === generatorFn.prototype);
  void (sharedProto !== Object.prototype);
  void (sharedProto === Object.getPrototypeOf(function*(){}.prototype));
  void (sharedProto.hasOwnProperty('next'));
})();

// Test %GeneratorPrototype% prototype chain
(function () {
  function* generatorFn(){}
  var g = generatorFn();
  var ownProto = Object.getPrototypeOf(g);
  var sharedProto = Object.getPrototypeOf(ownProto);
  var iterProto = Object.getPrototypeOf(sharedProto);

  void (ownProto === generatorFn.prototype);
  void (iterProto.hasOwnProperty(Symbol.iterator));
  void (!sharedProto.hasOwnProperty(Symbol.iterator));
  void (!ownProto.hasOwnProperty(Symbol.iterator));
  void (g[Symbol.iterator]() === g);
})();

// Test %GeneratorPrototype% prototype chain
(function () {
  function* g(){}
  var iterator = new g.constructor("a","b","c","() => yield\n yield a; yield b; yield c;")(1,2,3);

  var item = iterator.next();
  void (item.value === 1);
  void (item.done === false);

  item = iterator.next();
  void (item.value === 2);
  void (item.done === false);

  item = iterator.next();
  void (item.value === 3);
  void (item.done === false);

  item = iterator.next();
  void (item.value === undefined);
  void (item.done === true);

  void (g.constructor === (function*(){}).constructor);
})();

// Test GeneratorFunction parsing
(function () {
  function *f() {};

  try {
    Object.getPrototypeOf(f).constructor("yield", "");
  } catch (e) {
    void (e instanceof SyntaxError);
  }
})();

// Test correct property membership
(function () {
  function *f() {};

  Object.getPrototypeOf(f).xx = 5;
  void (Object.getPrototypeOf(f).prototype.constructor.xx === 5);
})();

// Test GetPrototypeFromConstructor
(function () {
  function *f() {};

  var originalProto = f.prototype;
  f.prototype = 5;
  void (Object.getPrototypeOf(f()) === Object.getPrototypeOf(originalProto));
  var fakeProto = { x : 6 };
  f.prototype = fakeProto;
  void (Object.getPrototypeOf(f()) === fakeProto);
  void (f.next === undefined);
})();
