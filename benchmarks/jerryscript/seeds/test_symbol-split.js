var split = RegExp.prototype[Symbol.split];

try {
  split.call (0, "string");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  split.call (new RegExp(), {
    toString: () => {
      throw "abrupt string"
    }
  });
  void (false);
} catch (e) {
  void (e === "abrupt string");
}

try {
  var o = {};
  o.constructor = "ctor";
  split.call (o, "str");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  var o = {};
  var c = {};
  o.constructor = c;
  Object.defineProperty (c, Symbol.species, { get: function () { throw "abrupt species";} });

  split.call (o, "str");
  void (false);
} catch (e) {
  void (e === "abrupt species");
}

try {
  split.call ({
    get flags() {
      throw "abrupt flags";
    }
  }, "string");
  void (false);
} catch (e) {
  void (e === "abrupt flags");
}

try {
  split.call ({ toString: function () { return "s"; }, flags: "g"},
              "string",
              { valueOf: function () { throw "abrupt limit"; } });
  void (false);
} catch (e) {
  void (e === "abrupt limit");
}

var exec = RegExp.prototype.exec;

try {
  Object.defineProperty(RegExp.prototype, "exec", { get : function() { throw "abrupt get exec"; }})
  split.call ({ toString: function () { return "s"; }, flags: "g"},
              "string")
  void (false);
} catch (e) {
  void (e === "abrupt get exec");
}

try {
  Object.defineProperty(RegExp.prototype, "exec", { value: function (str) {
    this.lastIndex++;
    return { get length() { throw "abrupt match length"; }}
  }});
  split.call ({ toString: function () { return "s"; }, flags: "g"},
              "string");
  void (false);
} catch (e) {
  void (e === "abrupt match length");
}

try {
  Object.defineProperty(RegExp.prototype, "exec", { value: function (str) {
    this.lastIndex++;
    return { length: 2, get 1() { throw "abrupt capture"; }}
  }});
  split.call ({ toString: function () { return "s"; }, flags: "g"},
              "string");
  void (false);
} catch (e) {
  void (e === "abrupt capture");
}

Object.defineProperty(RegExp.prototype, "exec", { value: function (str) {
  this.lastIndex = 10;
  return { };
}});

var result = split.call ({flags: "g"}, "string");

void (result.length === 2)
void (result[0] === "")
void (result[1] === "")
