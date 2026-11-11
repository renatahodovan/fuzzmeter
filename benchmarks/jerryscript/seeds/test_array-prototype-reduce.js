// This test will not pass on FLOAT32 due to precision issues

var func = function(a, b) {
  return a + b;
}

// check function type
try {
  [0].reduce(new Object());
  void (false);
}
catch(e) {
  void (e instanceof TypeError);
}

// check for init value
try {
  [].reduce(func);
  void (false);
}
catch(e) {
  void (e instanceof TypeError);
}

// various checks
void ([].reduce(func, 1) === 1);

void ([].reduce(func, undefined) === undefined);

void ([0].reduce(func) === 0);

void ([0, 1].reduce(func) === 1);

void ([0, 1].reduce(func, 1) === 2);

void ([0, 1, 2, 3].reduce(func, 1) === 7);

void (["A","B"].reduce(func) === "AB");

void (["A","B"].reduce(func, "Init:") === "Init:AB");

void ([0, 1].reduce(func, 3.2) === 4.2);

void ([0, "x", 1].reduce(func) === "0x1");

void ([0, "x", 1].reduce(func, 3.2) === "3.2x1");

var long_array = [0, 1];
void (long_array.reduce(func,10) === 11);

long_array[10000] = 1;
void (long_array.reduce(func,10) === 12);

var accessed = false;
function callbackfn(prevVal, curVal, idx, obj) {
    accessed = true;
    return typeof prevVal === "undefined";
}

var obj = { 0: 11, length: 1 };

void (Array.prototype.reduce.call(obj, callbackfn, undefined) === true && accessed);
