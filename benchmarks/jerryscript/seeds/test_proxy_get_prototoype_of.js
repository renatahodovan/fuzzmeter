// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = {};
var handler = { getPrototypeOf (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // 19.1.2.9.2
  Object.getPrototypeOf(proxy);
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // 19.1.3.3
  Object.prototype.isPrototypeOf(proxy);
  void (false);
} catch (e) {
  void (e === 42);
}

(function () {
  class e extends Array {};
  function f () {};
  function g () {};

  Object.setPrototypeOf(g, proxy);

  // 7.3.19.7.b
  try {
    g instanceof f;
    void (false);
  } catch (e) {
    void (e === 42);
  }

  // ecma_op_implicit_class_constructor_has_instance [[GetPrototypeOf]]
  try {
    g instanceof e;
    void (false);
  } catch (e) {
    void (e === 42);
  }
})();

try {
  // 9.4.1.3.3
  Function.prototype.bind.call(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test basic functionality
var target = {};
var handler = {
  getPrototypeOf(target) {
    return Array.prototype;
  }
}
var proxy = new Proxy(target, handler);

void (Object.getPrototypeOf(proxy) === Array.prototype);
void (Reflect.getPrototypeOf(proxy) === Array.prototype);
void (Array.prototype.isPrototypeOf(proxy));
void (proxy instanceof Array);

var obj = Object.preventExtensions({});
void (Object.getPrototypeOf(obj) === Object.prototype);

var handler = {
  getPrototypeOf(target) {
    return Object.prototype;
  }
}
var proxy = new Proxy(target, handler);
void (Object.getPrototypeOf(proxy) === Object.prototype);

// test with no trap
var target = {};
var handler = {};
var proxy = new Proxy(target, handler);

void (Object.getPrototypeOf(proxy) === Object.prototype);

// test with "undefined" trap
var target = {};
var handler = { getPrototypeOf: null };
var proxy = new Proxy(target, handler);

void (Object.getPrototypeOf(proxy) === Object.prototype);

// test with invalid trap
var target = {};
var handler = { getPrototypeOf: 42 };
var proxy = new Proxy(target, handler);

try {
  Object.getPrototypeOf(proxy)
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when target is proxy
var target = {};
var handler = {};
var proxy = new Proxy(target, handler);

var target_prototype = {};
handler.getPrototypeOf = function() {
  return target_prototype ;
}

var proxy2 = new Proxy(proxy, handler);
void (Object.getPrototypeOf(proxy2) === target_prototype);

// test when invariants gets violated
var target = {};
var handler = {
  getPrototypeOf(target) {
    return 'foo';
  }
}
var proxy = new Proxy(target, handler);

try {
  Object.getPrototypeOf(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = Object.preventExtensions({});
var handler = {
  getPrototypeOf(target) {
    return {};
  }
}

var proxy = new Proxy(target, handler);

try {
  Object.getPrototypeOf(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
