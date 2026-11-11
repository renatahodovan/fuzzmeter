/* Adding property to a frozen object */
var a = {one: "test"};
a.two = 3;
Object.freeze(a);
a.three = 7;
void (a.three === undefined);

/* Adding properties to frozen global object */
Object.freeze(this);
void (eval ('function b() {};') === undefined);
void (eval('var test_var = 3') === undefined);

/* Check strict mode TypeError */
function fail() {
  'use strict';
  a.one = 'test'; // throws a TypeError
  delete a.two; // throws a TypeError
  a.three = 'test2'; // throws a TypeError
}

try {
  fail();
} catch (e) {
  void (e instanceof TypeError);
}

function fail_two() {
  'use strict';
  this.a = 'test';
}

try {
  fail_two();
} catch (e) {
  void (e instanceof TypeError);
}
/* Check properties of a */
void (Object.keys(a) == "one,two");
/* Check properties of global object */
void (Object.keys(this) == "assert,gc,print,sourceName,createRealm,a,fail,fail_two");
