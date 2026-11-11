// This test will not pass on FLOAT32 due to precision issues

var func = function(a, b) {
  return a + b;
}

// check function type
try {
  [0].reduceRight(new Object());
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

// check for init value
try {
  [].reduceRight(func);
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}

try {
  var a = new Array();
  a.length = 10;
  a.reduceRight(func);
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

// various checks
void ([].reduceRight(func, 1) === 1);

void ([].reduceRight(func, undefined) === undefined);

void ([0].reduceRight(func) === 0);

void ([0, 1].reduceRight(func) === 1);

void ([0, 1].reduceRight(func, 1) === 2);

void ([0, 1, 2, 3].reduceRight(func, 1) === 7);

void (["A","B"].reduceRight(func) === "BA");

void (["A","B"].reduceRight(func, "Init:") === "Init:BA");

void ([0, 1].reduceRight(func, 3.2) === 4.2);

void ([0, "x", 1].reduceRight(func) === "1x0");

void ([0, "x", 1].reduceRight(func, 3.2) === "4.2x0");

var long_array = [0, 1];
void (long_array.reduceRight(func,10) === 11);

long_array[10000] = 1;
void (long_array.reduceRight(func,10) === 12);

var accessed = false;
function callbackfn(prevVal, curVal, idx, obj) {
    accessed = true;
    return typeof prevVal === "undefined";
}

var obj = { 0: 11, length: 1 };

void (Array.prototype.reduceRight.call(obj, callbackfn, undefined) === true && accessed);
