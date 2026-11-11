// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = {};
var handler = { preventExtensions (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // 7.3.14
  Object.freeze(proxy)
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // 7.3.14
  Object.seal(proxy)
  void (false);
} catch (e) {
  void (e === 42);
}

// test with no trap
var target = {};
var handler = {};
var proxy = new Proxy(target, handler);

void (Object.isExtensible(target) === true);
void (Object.isExtensible(proxy) === true);
Object.preventExtensions(proxy);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);

// test with "undefined" trap
var target = {};
var handler = { preventExtensions: null };
var proxy = new Proxy(target, handler);

void (Object.isExtensible(target) === true);
void (Object.isExtensible(proxy) === true);
Object.preventExtensions(proxy);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);

// test with invalid trap
var target = {};
var handler = { preventExtensions: 42 };
var proxy = new Proxy(target, handler);

try {
  Object.preventExtensions(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test with valid trap
var target = { foo: "bar" };
var handler = {
  preventExtensions(target) {
    target.foo = "foo"
    Object.preventExtensions(target);
    return true;
  }
}

var proxy = new Proxy(target, handler);
void (Object.isExtensible(target) === true);
void (Object.isExtensible(proxy) === true);
void (target.foo === "bar");
Object.preventExtensions(proxy);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);
void (target.foo === "foo");

// test when invariants gets violated
var target = {};
var handler = {
  preventExtensions(target) {
    return true;
  }
}

var proxy = new Proxy(target, handler);

try {
  Object.preventExtensions(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when target is proxy
var target = {};
var handler = {
  preventExtensions(target) {
    Object.preventExtensions(target);
    return true;
  }
}

var proxy1 = new Proxy(target, handler);
var proxy2 = new Proxy(proxy1, handler);

void (Object.isExtensible(target) === true);
void (Object.isExtensible(proxy1) === true);
void (Object.isExtensible(proxy2) === true);
Object.preventExtensions(proxy2);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy1) === false);
void (Object.isExtensible(proxy2) === false);

var target = {};
var handler = {
  preventExtensions(target) {
    return true;
  }
}

var proxy1 = new Proxy(target, handler);
var proxy2 = new Proxy(proxy1, handler);

try {
  Object.preventExtensions(proxy2);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
