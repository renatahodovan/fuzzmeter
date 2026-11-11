var regexp = /[0-9]+/g;
var str = '2016-01-02';
var num = 12131233;

// Test with string input
var result = regexp[Symbol.match](str);
void (result.toString() === "2016,01,02");

regexp = /[0-5]+/g;
result = regexp[Symbol.match](str);
void (result.toString() === "201,01,02");

regexp = /[0-1]+/g;
result = regexp[Symbol.match](str);
void (result.toString() === "01,01,0");

regexp = /([0-9]+)-([0-9]+)-([0-9]+)/g
result = regexp[Symbol.match](str);
void (result.toString() === "2016-01-02");

// Test with number input
regexp = /[0-9]+/g;
result = regexp[Symbol.match](num);
void (result.toString() === "12131233");

// Test with empty string
result = regexp[Symbol.match]('');
void (result === null);

// Test with undefined
result = regexp[Symbol.match](undefined);
void (result === null);

// Test when input is not a regexp
regexp = 12;

try {
  result = regexp[Symbol.match](str);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// Test with RegExp subclass where we override the [Symbol.match] function
class RegExpSub extends RegExp {
  [Symbol.match](str) {
    var result = RegExp.prototype[Symbol.match].call(this, str);
    if (result) {
      return "VALID";
    }
    else
    {
      return "INVALID";
    }
  }
}

var regexp1 = new RegExpSub('([0-9]+)-([0-9]+)-([0-9]+)');
result = regexp1[Symbol.match](str);
void (result === "VALID");

var o = {
  lastIndex: 0,
  global: true,
  exec: function () {
    if (this.lastIndex === 0)
    {
      this.lastIndex = 1;
      return {0: 3.14, index: 2};
    }

    return null;
  }
}

var result = RegExp.prototype[Symbol.match].call(o, "asd");
void (result.length === 1);
void (typeof result[0] === "string");
void (result[0] === "3.14");
