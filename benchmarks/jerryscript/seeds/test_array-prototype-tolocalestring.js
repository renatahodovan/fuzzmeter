void ([].toLocaleString() === "");
void ([1].toLocaleString() === "1");
void ([1,2].toLocaleString() === "1,2");
void ([1,2,3].toLocaleString() === "1,2,3");

var test_ok = {
  length: 1,
  toLocaleString: function() { return "1"; }
};

void ([3, test_ok, 4, test_ok].toLocaleString() === "3,1,4,1");


var obj = { toLocaleString: function() {} };
var test_non_str_locale = [undefined, obj, null, obj, obj];

void (test_non_str_locale.toLocaleString() === ",undefined,,undefined,undefined");

var test_fail = {
  toLocaleString: "FAIL"
};

try {
  [test_fail].toLocaleString();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}


var test_fail_call = {
  toLocaleString: function() { throw new ReferenceError("foo"); }
};


try {
  [1, 2, test_fail_call].toLocaleString();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}
