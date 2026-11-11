var array = ["foo", [], Infinity, 4]
void (array.length === 4);

void (array.pop() === 4)
void (array.length === 3);

void (array.pop() === Infinity);
void (array.length === 2);

var a = array.pop()
void (a instanceof Array);
void (array.length === 1);

void (array.pop() === "foo");
void (array.length === 0);

void (array.pop() === undefined);
void (array.length === 0);

// Checking behavior when unable to get length
var obj = { pop : Array.prototype.pop };
Object.defineProperty(obj, 'length', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.pop();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when unable to set length
var obj = { pop : Array.prototype.pop };
Object.defineProperty(obj, 'length', { 'set' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.pop();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

// Checking behavior when no length property defined
var obj = { pop : Array.prototype.pop };
void (obj.length === undefined)
void (obj.pop() === undefined)
void (obj.length === 0)

// Checking behavior when unable to get element
var obj = { pop : Array.prototype.pop, length : 1 };
Object.defineProperty(obj, '0', { 'get' : function () {throw new ReferenceError ("foo"); } });

try {
  obj.pop();
  void (false);
} catch (e) {
  void (e.message === "foo");
  void (e instanceof ReferenceError);
}

/* ES v5.1 15.4.4.6.5.c
   Checking behavior when unable to delete property */
var obj = {pop : Array.prototype.pop, length : 2};
Object.defineProperty(obj, '1', function () {});

try {
  obj.pop();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* ES v5.1 15.4.4.6.5.d
   Checking behavior when array is not modifiable */
var obj = {pop : Array.prototype.pop, length : 2};
Object.freeze(obj);

try {
  obj.pop();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
