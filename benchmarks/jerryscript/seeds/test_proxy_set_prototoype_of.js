// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = {};
var handler = { setPrototypeOf (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // 19.1.2.18
  Object.setPrototypeOf(proxy, {});
  void (false);
} catch (e) {
  void (e === 42);
}

// test basic funcionality
var targetProto = {};
var target = {
  foo: false
};

var handler = {
  setPrototypeOf(target, targetrProto) {
    target.foo = true;
    return false;
  }
};

var proxy = new Proxy(target, handler);

void (Reflect.setPrototypeOf(proxy, targetProto) === false);
void (target.foo === true);

try {
  Object.setPrototypeOf(proxy, targetProto);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Object.setPrototypeOf(proxy, undefined);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

try {
  Object.setPrototypeOf(proxy, 1);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {};
var handler = {};
var prototype = [];

var proxy = new Proxy(target, handler);

Object.setPrototypeOf(proxy, prototype);
void (Object.getPrototypeOf(target) === prototype);

handler.setPrototypeOf = function(target, proto) {
  return false;
};

try {
  Object.setPrototypeOf(proxy, {});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

handler.setPrototypeOf = function(target, proto) {
  return undefined;
};

try {
  Object.setPrototypeOf(proxy, {});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

handler.setPrototypeOf = function(proto) {};

try {
  Object.setPrototypeOf(proxy, {});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var proto = {};
Object.setPrototypeOf(proto, Function.prototype);

var seen_prototype;
var seen_target;

handler.setPrototypeOf = function(target, proto) {
  seen_target = target;
  seen_prototype = proto;
  return true;
}

Object.setPrototypeOf(proxy, proto);
void (target === seen_target);
void (proto === seen_prototype);

// test when target is proxy
var target = {};
var handler = {};
var handler2 = {};
var target2 = new Proxy(target, handler2);
var proxy2 = new Proxy(target2, handler);
var prototype = [2,3];

Object.setPrototypeOf(proxy2, prototype);

void (prototype === Object.getPrototypeOf(target));

// test when invariants gets violated
var target = {};
var handler = {
    setPrototypeOf(target, proto) {
        Object.setPrototypeOf(target, Function.prototype);
        Object.preventExtensions(target);
        return true;
    }
}

var proxy = new Proxy(target, handler);

try {
  Object.setPrototypeOf(proxy, Array.prototype);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
