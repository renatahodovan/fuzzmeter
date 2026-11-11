// Copyright 2014 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

void (Reflect.has ({x: 0}, 'x') === true);
void (Reflect.has ({x: 0}, 'y') === false);

void (Reflect.has ({x: 0}, 'toString') === true);

var object = {
  prop: 'Apple'
};

void (Reflect.has (object, 'prop') === true);

void (2 === Reflect.has.length);

try {
  Reflect.has ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.has (42, 'batcat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.has (null, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {bat: 42};
var a = { [Symbol.toPrimitive]: function () { return 'bat' } };
var b = { [Symbol.toPrimitive]: function () { throw 'cat' } };

void (Reflect.has (target, a) === true);

try {
  Reflect.has (target, b);
  void (false);
} catch (e) {
  void (e === 'cat');
}
