// Copyright 2017 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var object1 = {
  x: "Bat",
  y: "Cat"
};

void (Reflect.get (object1, 'y') === "Cat");

try {
  Reflect.get ();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (Reflect.get ({}) === undefined);

var o = {x: 10};
function foo () {
  try {
    return Reflect.get (o, "x");
  } catch (e) {
    return 1;
  }
}

void (10 === foo());

var c = {};
function foo2 (a) {
  try {
    return Reflect.get (c, a);
  } catch (e) {
    return 1;
  }
}

void (1 === foo2 ({[Symbol.toPrimitive]() { throw new Error(); }}));
