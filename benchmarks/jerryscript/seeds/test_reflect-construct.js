try {
  Reflect.construct ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (Date);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var d = Reflect.construct (Date, [1776, 6, 4]);
void (d instanceof Date);
void (d.getFullYear () === 1776);

function func1 (a, b, c) {
  this.sum = a + b + c;
}

var args = [1, 2, 3];
var object1 = new func1 (...args);
var object2 = Reflect.construct (func1, args);

void (object2.sum === 6);
void (object1.sum === 6);

function CatClass () {
  this.name = 'Cat';
}

function DogClass () {
  this.name = 'Dog';
}

var obj1 = Reflect.construct (CatClass, args, DogClass);
void (obj1.name === 'Cat');
void (!(obj1 instanceof CatClass));
void (obj1 instanceof DogClass);

try {
  Reflect.construct (func1, 5, 5);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.construct (5, 5);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

function func2 () {
  throw 5;
}

try {
  Reflect.construct (func2, {});
  void (false);
} catch (e) {
  void (e === 5);
}
