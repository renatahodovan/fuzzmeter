// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = function () {};
var handler = { defineProperty (target) {
  throw 42;
}, construct () {
  return {};
}};

var proxy = new Proxy(target, handler);

// 22.1.2.3.8.c
Array.of.call(proxy, 5)

// test basic functionality
var g_target, g_name;

var handler = {
  defineProperty: function(target, name, desc) {
    g_target = target;
    g_name = name;
    return true;
  }
}

var target = {};
var proxy = new Proxy(target, handler);
var desc = { value: 1, writable: true, configurable: true };

Object.defineProperty(proxy, "foo", desc);

void (target === g_target);
void ("foo" === g_name);

var handler = {
  defineProperty: function(target, name, desc) {
    Object.defineProperty(target, name, desc);
  }
}

var proxy = new Proxy(target, handler);

try {
  Object.defineProperty(proxy, "bar", desc);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var bar = Object.getOwnPropertyDescriptor(proxy, "bar");
void (bar.value === 1);
void (bar.writable);
void (bar.configurable);

try {
  Object.defineProperty(proxy, "name", {});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}


// test when trap is not callable
var target = {};
var handler = {
  defineProperty: 1
}

var proxy = new Proxy(target, handler);

try {
  Object.defineProperty(proxy, "foo", {value: "foo"});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when trap is undefined
var target = {};
var handler = {
  defineProperty: undefined
}

var proxy = new Proxy(target, handler);
var desc = { value: 1 };

Object.defineProperty(proxy, "prop1", desc);
void (proxy.prop1 === 1);

var target2 = {};
var proxy2 = new Proxy(target2, {});

Object.defineProperty(proxy2, "prop2", desc);
void (proxy2.prop2 === 1);

// test when invariants gets violated
var target = {};
var handler = {
  defineProperty: function(target, name, desc) {
    return true;
  }
}

var proxy = new Proxy(target, handler);

Object.preventExtensions(target);

try {
  Object.defineProperty(proxy, "foo", {value: 1});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {};
var desc = {value: 1, writable: true, configurable: false, enumerable: true};

var proxy = new Proxy(target, handler);

try {
  Object.defineProperty(proxy, "foo", desc);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var target = {};
var handler = {
  defineProperty: function(target, name, desc) {
    return true;
  }
}

var proxy = new Proxy(target, handler);

Object.defineProperty(target, "foo", {value: 1, writable: false, configurable: false});

try {
  Object.defineProperty(proxy, 'foo', {value: 2});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

target.bar = "baz";

try {
  Object.defineProperty(proxy, 'bar', {value: 2, configurable: false});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var trapCalls = 0;
var p = new Proxy({}, {
  defineProperty: function(t, prop, desc) {
    Object.defineProperty(t, prop, {
      configurable: false,
      writable: true,
    });

    trapCalls++;
    return true;
  },
});

try {
  Reflect.defineProperty (p, "prop", {
    writable: false,
  });
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (trapCalls == 1)
