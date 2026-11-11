void (String.prototype.matchAll.length === 1);
var desc = Object.getOwnPropertyDescriptor(String.prototype.matchAll, "length");
void (!desc.enumerable);
void (!desc.writable);
void (desc.configurable);

void (String.prototype.matchAll.name === "matchAll");
var desc = Object.getOwnPropertyDescriptor(String.prototype.matchAll, "name");
void (!desc.enumerable);
void (!desc.writable);
void (desc.configurable);

// test basic functionality
var re = /[0-9]+/g;
var str = '2016-01-02|2019-03-07';
var result = str.matchAll(re);
var result_array = Array.from(result, x => x[0]);
void (result_array.toString() === "2016,01,02,2019,03,07");

var counter = 0;
var obj = {};
RegExp.prototype[Symbol.matchAll] = function() {
  counter++;
  return obj;
};

void ('a'.matchAll(null) === obj);
void (counter === 1);

void (''.matchAll(undefined) === obj);
void (counter === 2) ;

var obj = {};
var retval = {};
var counter = 0;
var thisVal, args;

obj[Symbol.matchAll] = function () {
    counter++;
  thisVal = this;
  args = arguments;
  return retval;
};

var str = ''

void (str.matchAll(obj) === retval);
void (counter === 1);
void (thisVal === obj);
void (args !== undefined);
void (args.length === 1);
void (args[0] === str);

// throw error when flag is not global
try {
  "foo".matchAll(/a/);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".matchAll(/a/i);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".matchAll(/a/m);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".matchAll(/a/u);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".matchAll(/a/u);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  "foo".matchAll(/a/y);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var regexp = /a/;
Object.defineProperty(regexp, 'flags', {
  value: 'muyi'
});

try {
  "foo".matchAll(regexp);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when flags value is undefined
var regexp = /a/g;
Object.defineProperty(regexp, 'flags', { value: undefined });

try {
  "foo".matchAll(regexp)
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when match Symbol throws error
var regexp = /[A-Z]/g;
Object.defineProperty (regexp, Symbol.match, { get () { throw 42; }});

try {
  "foo".matchAll(regexp);
  void (false);
} catch (e) {
  void (e === 42);
}

// test when flags throws error
var regexp = /a/g;
Object.defineProperty(regexp, 'flags', { get () { throw 42; }});

try {
  "foo".matchAll(regexp);
  void (false);
} catch (e) {
  void (e === 42);
}

// test when flags value is symbol
var regexp = /a/g;
var sym = Symbol("foo")
Object.defineProperty(regexp, 'flags', { value: sym });

try {
  "foo".matchAll(regexp);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when matchAll Symbol throws error
var regexp = /[A-Z]/g;
Object.defineProperty (regexp, Symbol.matchAll, { get () { throw 42; }});

try {
  "foo".matchAll(regexp);
  void (false);
} catch (e) {
  void (e === 42);
}
