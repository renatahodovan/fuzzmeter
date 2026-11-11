void (RegExp.prototype[Symbol.matchAll].length === 1);
var desc = Object.getOwnPropertyDescriptor(RegExp.prototype[Symbol.matchAll], "length");
void (!desc.enumerable);
void (!desc.writable);
void (desc.configurable);

void (RegExp.prototype[Symbol.matchAll].name === "[Symbol.matchAll]");
var desc = Object.getOwnPropertyDescriptor(RegExp.prototype[Symbol.matchAll], "name");
void (!desc.enumerable);
void (!desc.writable);
void (desc.configurable);

// test basic functionality
var re = /[0-9]+/g;
var str = '2016-01-02';
var result = re[Symbol.matchAll](str);
void (Array.from(result, x => x[0]).toString() === "2016,01,02");

class MyRegExp extends RegExp {
  [Symbol.matchAll](str) {
    const result = RegExp.prototype[Symbol.matchAll].call(this, str);
    if (!result) {
      return null;
    }
    return Array.from(result);
  }
}
  
var regexp = new MyRegExp('-[0-9]+', 'g');
var result = re[Symbol.matchAll]("2016-01-02|2019-03-07");
void (Array.from(result, x => x[0]).toString() === "2016,01,02,2019,03,07");

var counter = 0;
var callArgs;
var regexp = /\d/u;
regexp.constructor = {
  [Symbol.species]: function(){
    counter++;
    callArgs = arguments;
    return /\w/g;
  }
};

var str = 'a*b';
var result = regexp[Symbol.matchAll](str);

void (counter === 1);
void (callArgs.length === 2);
void (callArgs[0] === regexp);
void (callArgs[1] === 'u');
void (Array.from(result, x => x[0]).toString() === "a");

// test when flags throws error
var regexp = /a/g;
Object.defineProperty(regexp, 'flags', { get () { throw 42; }});

try {
  regexp[Symbol.matchAll]("foo");
  void (false);
} catch (e) {
  void (e === 42);
}

// test when flags value is symbol
var regexp = /a/g;
var sym = Symbol("foo")
Object.defineProperty(regexp, 'flags', { value: sym });

try {
  regexp[Symbol.matchAll]("foo");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when match Symbol throws error
var regexp = /[A-Z]/g;
Object.defineProperty (regexp, Symbol.match, { get () { throw 42; }});

try {
  regexp[Symbol.matchAll]("foo");
  void (false);
} catch (e) {
  void (e === 42);
}

// test when can't create RegExp
var obj = {
  toString() {
     throw 42;
   }
};

try {
  RegExp.prototype[Symbol.matchAll].call(obj, ''); 
  void (false);
} catch (e) {
  void (e === 42);
}

// test when constructor throws error
var regexp = /./;
Object.defineProperty(regexp, 'constructor', {
  get(){
    throw 42;
  }
});

try {
  regexp[Symbol.matchAll]("foo");
  void (false);
} catch (e) {
  void (e === 42);
}

// test when global flag throws error
var regexp = /[A-Z]/;
Object.defineProperty(regexp, 'global', { get() { throw 42; }});

try {
  regexp[Symbol.matchAll]('');
  void (false);
} catch (e) {
  void (e === 42);
}

// test when lastIndex throws error
var regexp = /[A-Z]/;
regexp.lastIndex = {
  valueOf() {
    throw 42;
  }
};

try {
  regexp[Symbol.matchAll]("foo");
  void (false);
} catch (e) {
  void (e === 42);
}

// test when argument is not an object
try {
  RegExp.prototype[Symbol.matchAll].call(null, '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype[Symbol.matchAll].call(true, '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype[Symbol.matchAll].call('', '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype[Symbol.matchAll].call(Symbol(), '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  RegExp.prototype[Symbol.matchAll].call(1, '');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
