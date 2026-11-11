function assertThrows(str, error) {
  try {
    eval(str);
    void (false);
  } catch (e) {
    if (typeof error === "function") {
      void (e instanceof error);
    } else {
      void (e === error)
    }
  }
}

// https://www.ecma-international.org/ecma-262/6.0/#sec-string.raw 21.1.2.4
// Note: the string error messages represents the nth step of the routine
var abruptTests = [
  ["undefined", TypeError], // 3.
  ["{ get raw() { throw '5'; } }", '5'],
  ["{ raw : undefined }", TypeError], // 5.toObject
  ["{ raw : { get length() { throw '7.1'; } } }", '7.1'],
  ["{ raw : { length : { toString() { throw '7.2'; } } } }", '7.2'],
  ["{ raw : { length: 2, get '0'() { throw '12.b.1'} } }", '12.b.1'],
  ["{ raw : { length: 2, '0' : { toString() { throw '12.b.2';} } } }", '12.b.2'],
  ["{ raw : { length: 2, '0' : 1 } }, { toString() { throw '12.h';} }", '12.h'],
];

abruptTests.forEach(e => {
  assertThrows("String.raw(" + e[0] + ")", e[1]);
});

// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/raw
void (String.raw`Hi\n${2+3}!` === 'Hi\\n5!');
void (String.raw`Hi\u000A!` === 'Hi\\u000A!');

let name = 'Bob';
void (String.raw`Hi\n${name}!` === "Hi\\nBob!");

let str = String.raw({
  raw: ['foo', 'bar', 'baz']
}, 2 + 3, 'Java' + 'Script');
void (str === "foo5barJavaScriptbaz");

void (String.raw({ raw: 'test' }, 0, 1, 2) === "t0e1s2t");

var get = [];
var raw = new Proxy({length: 2, 0: '', 1: ''}, { get: function(o, k) { get.push(k); return o[k]; }});
var p = new Proxy({raw: raw}, { get: function(o, k) { get.push(k); return o[k]; }});
String.raw(p);
void (get + '' === "raw,length,0,1");

void (String.raw`\\` == "\\\\")
void (String.raw`\`` == "\\`")
void (String.raw`\
\
` == "\\\n\\\n")
void (String.raw`\ ` == "\\\u2029")
