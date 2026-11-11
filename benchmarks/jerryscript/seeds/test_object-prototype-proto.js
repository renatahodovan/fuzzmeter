try {
  eval('var o = { __proto__ : 5, __proto__ : 5 }');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

var f = function(){};
void ((new f()).__proto__ === f.prototype);

var o = {};
o.__proto__ = Array.prototype;
void (o instanceof Array);

var obj = Object.create(null)
p = {};
obj.__proto__ = p;
void (Object.getPrototypeOf(obj) !== p);

var Circle = function () {};
var shape = {};
var circle = new Circle();

shape.__proto__ = circle;

void (Object.getPrototypeOf(shape) === circle);
void (shape.__proto__ === circle);

void (Object.prototype.hasOwnProperty('__proto__') === true);

var desc = Object.getOwnPropertyDescriptor(Object.prototype,"__proto__");
void ((desc && "get" in desc && "set" in desc && desc.configurable && !desc.enumerable) === true);

void ((Object.getOwnPropertyNames(Object.prototype).indexOf('__proto__') > -1) === true);

try {
  shape.__proto__ = shape;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var o2 = { ["__proto__"] : null };
void (o2.__proto__ === null);
void (Object.getPrototypeOf(o2) === Object.prototype);

var o3 = { __proto__ : null };
void (o3.__proto__ === undefined);
void (Object.getPrototypeOf(o3) === null);

var o4 = { "__proto__" : null };
void (o4.__proto__ === undefined);
void (Object.getPrototypeOf(o4) === null);

var __proto__ = [];
var o5 = { __proto__ };
void (o5.__proto__ === __proto__);
void (Object.getPrototypeOf(o5) === Object.prototype);

var o6 = { __proto__() { return "42" } };
void (o6.__proto__() === "42");
void (Object.getPrototypeOf(o6) === Object.prototype);

var o7 = { __\u0070r\u006ft\u006f__: null };
void (o7.__proto__ === undefined);
void (Object.getPrototypeOf(o7) === null);

var o8 = { };
o8.__proto__ = Array.prototype;
void (Object.getPrototypeOf(o8) === Array.prototype);

var str1 = '{"__proto__": [] }';
var obj1 = JSON.parse(str1);
void (Object.getPrototypeOf(obj1) === Object.prototype);
void (Array.isArray(obj1.__proto__));
