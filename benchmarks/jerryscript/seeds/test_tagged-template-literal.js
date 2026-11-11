// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Template_literals
// Tagged templates
var person = 'Mike';
var age = 28;

function myTag(strings, personExp, ageExp) {
  void (strings[0] == "That ");
  void (strings[1] == " is a ");
  var str0 = strings[0];
  var str1 = strings[1];

  var ageStr;
  if (ageExp > 99){
    ageStr = 'centenarian';
  } else {
    ageStr = 'youngster';
  }

  return `${str0}${personExp}${str1}${ageStr}`;
}

var output = myTag`That ${ person } is a ${ age }`;
void (output === "That Mike is a youngster");

function template(strings, ...keys) {
  return (function(...values) {
    var dict = values[values.length - 1] || {};
    var result = [strings[0]];
    keys.forEach(function(key, i) {
      var value = Number.isInteger(key) ? values[key] : dict[key];
      result.push(value, strings[i + 1]);
    });
    return result.join('');
  });
}

var t1Closure = template`${0}${1}${0}!`;
void (t1Closure('Y', 'A') === "YAY!");
var t2Closure = template`${0} ${'foo'}!`;
void (t2Closure('Hello', {foo: 'World'}) === "Hello World!");

// Raw strings
(function () {
  function tag(strings) {
    void (strings.raw[0].length === 40);
  }

  tag`string text line 1 \n string text line 2`;
})();

void (String.raw`Hi\n${2+3}!` === "Hi\\n5!");

(function () {
  function empty(strings, ...params) {
    void (strings.length === 4);
    void (strings.raw.length === 4);
    void (params.length === 3);
    strings.forEach ((e) => void (e === ""));
    strings.raw.forEach ((e) => void (e === ""));
    params.forEach ((e) => void (e === 1));
  }

  empty`${1}${1}${1}`;
})();

(function () {
  function f (str) {
    return str.raw[0].length;
  }
  void (eval("f`a\u2029b`") === 3);
})();

(function () {
  function testRaw(parts, a, b) {
    void (parts instanceof Array);
    void (parts.raw instanceof Array);
    void (parts.length === 3);
    void (parts[0] === "str");
    void (parts[1] === "escaped\n");
    void (parts[2] === "");
    void (parts.raw.length === 3);
    void (parts.raw[0] === "str");
    void (parts.raw[1] === "escaped\\n");
    void (parts.raw[2] === "");
    void (a === 123);
    void (b === 456);
    return true;
  }

  void (testRaw `str${123}escaped\n${456}` === true);
})();

// TemplateStrings call site caching
(function () {
  let str = (arr) => arr;
  function getStr() {
    return str`foo`;
  }
  var chainedCall = getStr();
  var localCall = str`foo`;
  void (chainedCall === getStr() && chainedCall !== localCall);
})();

// TemplateStrings permanent caching
(function () {
  let str = (arr) => arr;
  function getStr() {
    return str`foo`;
  }
  var chainedCall = getStr();
  var localNew = new getStr();
  void (chainedCall === getStr() && chainedCall === localNew);
})();

var templateObject;

(function(p) {
  templateObject = p;
})`str`;

var desc = Object.getOwnPropertyDescriptor(templateObject, '0');
void (desc.writable === false);
void (desc.enumerable === true);
void (desc.configurable === false);

(function () {
  function f (strings, ...args) {
    return function () {
      return Array(...args);
    };
  }

  var a = new f`${1}${2}${3}`;
  void (a.length === 3);
  void (a[0] === 1);
  void (a[1] === 2);
  void (a[2] === 3);

  function g (strings, ...args) {
    return Array;
  }

  a = new g`${1}${2}${3}`(4, 5, 6);
  void (a.length === 3);
  void (a[0] === 4);
  void (a[1] === 5);
  void (a[2] === 6);

  try {
    new (g`${1}${2}${3}`(4, 5, 6));
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  function h (strings, ...args) {
    return 5;
  }

  try {
    new h`foo`;
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
})();
