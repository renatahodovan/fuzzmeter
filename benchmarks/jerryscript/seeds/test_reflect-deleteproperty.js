// Copyright 2014 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var object = {
  property: 'Batcat'
};

Reflect.deleteProperty (object, 'property');

void (object.property === undefined);

void (2 === Reflect.deleteProperty.length);

try {
  Reflect.deleteProperty ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.deleteProperty (42, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Reflect.deleteProperty (null, 'bat');
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {bat: 42};
var a = { [Symbol.toPrimitive]: function() { return 'bat' } };
var b = { [Symbol.toPrimitive]: function() { throw 'cat' } };

void (Reflect.deleteProperty (target, a));

try {
  Reflect.deleteProperty (target, b);
  void (false);
} catch (e) {
  void (e === 'cat');
}
