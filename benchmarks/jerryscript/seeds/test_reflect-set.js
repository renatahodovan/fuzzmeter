// Copyright 2014 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var object = {};
Reflect.set (object, 'property', 'batcat');

void (object.property === 'batcat');

var array = ['cat', 'cat', 'cat'];
Reflect.set (array, 2, 'bat');

void (array[2] === 'bat');

void (3 === Reflect.set.length);

try {
  Reflect.set ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.set (42, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.set (null, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {};
var a = { [Symbol.toPrimitive]: function () { return 'bat' } };
var b = { [Symbol.toPrimitive]: function () { throw 'cat' } };
void (Reflect.set (target, a, 42) === true);
void (42 === target.bat);

try {
  Reflect.set (null, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var y = [];
Object.defineProperty (y, 0, {value: 42, configurable: false});
void (Reflect.set (y, 'length', 0) === false);
void (Reflect.set (y, 'length', 2) === true);
