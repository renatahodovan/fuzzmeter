var obj = {};
var array = ['Apple', 'Banana', "zero", 0, obj, 'Apple'];

var index = array.at(0);
void (index === 'Apple');
void (array[index] === undefined);

void (array.at(array.length) === undefined);
void (array.at(array.length+1) === undefined);
void (array.at(array.length-1) === 'Apple');
void (array.at("1") === 'Banana');
void (array.at(-1) === 'Apple');
void (array.at("-1") === 'Apple');
void (array.at("-20") === undefined);

/* 7 */
var obj = {}
obj.length = 1;
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });
obj.at = Array.prototype.at;

try {
  obj.at(0);
  void (false);
} catch(e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

try {
  Array.prototype.at.call(undefined)
  void (false);
} catch(e) {
  void (e instanceof TypeError);
}
