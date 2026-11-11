var arrayPrototypeValues = Array.prototype.values;

function f_mapped() {
  void (typeof arguments[Symbol.iterator] === 'function');
  void (arguments[Symbol.iterator] === arrayPrototypeValues);
  void (Object.hasOwnProperty.call(arguments, Symbol.iterator));

  let sum = 0;
  for (a of arguments) {
    sum += a;
  }
  return sum;
};

function f_unmapped(b = 2) {
  void (typeof arguments[Symbol.iterator] === 'function');
  void (arguments[Symbol.iterator] === arrayPrototypeValues);
  void (Object.hasOwnProperty.call(arguments, Symbol.iterator));

  let sum = 0;
  for (a of arguments) {
    sum += a;
  }
  return sum;
};

void (f_mapped(1, 2, 3, 4, 5) === 15);
void (f_unmapped(1, 2, 3, 4, 5) === 15);

Object.defineProperty(Array.prototype, "values", { get : function () {
  /* should not be executed */
  void (false);
}});

void (f_mapped(1, 2, 3, 4, 5) === 15);
void (f_unmapped(1, 2, 3, 4, 5) === 15);
