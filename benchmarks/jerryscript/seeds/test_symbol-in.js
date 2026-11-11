var test_symbol = Symbol ('Test');

var obj = {};

void ((test_symbol in obj) === false);

obj[test_symbol] = 'value';

void ((test_symbol in obj) === true);
void (obj[test_symbol] === 'value');


var array = [];

void ((test_symbol in array) === false);

array[test_symbol] = 'value';

void ((test_symbol in array) === true);
void (array[test_symbol] === 'value');


void ((test_symbol in Symbol) === false);

try {
  test_symbol in test_symbol;
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}

try {
  test_symbol in 3;
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}

try {
  test_symbol in 'Test';
  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}
