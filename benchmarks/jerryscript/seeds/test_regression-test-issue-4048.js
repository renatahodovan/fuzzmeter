/* Single non-enumerable property leak check with Object.assign, */
var from = {};
Object.defineProperty (from, "abc", { enumerable: false, get: function() { return new String ("demo"); }})
void ((from.abc + "") === "demo");

var out = Object.assign ({}, from);
void (typeof (out.abc) === "undefined");

/* Test with Proxy */
var called_get = false;
var called_keys = false;
var called_desc = false;
var called_extra_get = false;

var prox = new Proxy (from, {
  get: function (target, key) {
    void (key === "ERR");
    called_get = true;
    throw new URIError("ERR");
  },
  ownKeys: function (target) {
    called_keys = true;
    return ["abc", "ERR"];
  },
  getOwnPropertyDescriptor: function(target, key) {
    if (key === "ERR") {
      called_desc = true;
      return { enumerable: true,
               get: function() {
                 /* This should never be called! */
                 called_extra_get = true;
                 return "ABC";
               },
               configurable: true,
      };
    }
    return Reflect.getOwnPropertyDescriptor(target, key);
  },
});

try {
  var prox_out = Object.assign ({}, prox);
  void (false);
} catch (ex) {
  void (ex instanceof URIError);
}

void (called_keys === true);
void (called_desc === true);
void (called_get === true);

void (called_extra_get === false);

/* Original test case from the issue report: test if there is a leak on exit. */
var result = Object.assign({}, RegExp);
