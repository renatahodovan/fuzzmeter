Number.isInteger = Number.isInteger || function (value) {
  return typeof value === 'number' &&
    isFinite (value) &&
    Math.floor (value) === value;
};

var now = Date.now ();

void (Number.isInteger (now));

var date = new Date(now); // Should not throw an error
