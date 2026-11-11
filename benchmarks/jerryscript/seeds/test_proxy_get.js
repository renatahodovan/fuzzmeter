// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = {};
var handler = { get (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // vm_op_get_value
  proxy.a
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // ecma_op_get_value_object_base
  proxy[2];
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // @@toPrimitive symbol
  proxy + "foo";
  void (false);
} catch (e) {
  void (e === 42);
}

// test basic funcionality
var target = {
  target_one: 1,
  prop: "value"
};

var handler = {handler: 1};
var proxy = new Proxy(target, handler);

void (proxy.prop === "value");
void (proxy.nothing === undefined);
void (proxy.handler === undefined);

handler.get = function () {return "value 2"};

void (proxy.prop === "value 2");
void (proxy.nothing === "value 2");
void (proxy.handler === "value 2");

var handler2 = new Proxy({get: function() {return "value 3"}}, {});
var proxy2 = new Proxy(target, handler2);

void (proxy2.prop === "value 3");
void (proxy2.nothing === "value 3");
void (proxy2.handler === "value 3");

var get = [];
var p = new Proxy([0,,2,,4,,], { get: function(o, k) { get.push(k); return o[k]; }});
Array.prototype.reverse.call(p);

void (get + '' === "length,0,4,2");

// test when get throws an error
var handler = new Proxy({}, {get: function() {throw 42;}});
var proxy = new Proxy ({}, handler);

try {
  proxy.prop;
  void (false);
} catch (e) {
  void (e === 42);
}

// test when trap is undefined
var handler = new Proxy({}, {get: function() {return undefined}});
var target = {prop: "value"};
var proxy = new Proxy(target, handler);
void (proxy.prop === "value");
void (proxy.prop2 === undefined);

// test when invariants gets violated
var target = {};
var handler = {get: function(r, p){if (p != "key4") return "value"}}
var proxy = new Proxy(target, handler);

void (proxy.key === "value");
void (proxy.key2 === "value");
void (proxy.key3 === "value");
void (proxy.key4 === undefined);

Object.defineProperty(target, "key", {
  configurable: false,
  writable: false,
  value: "different value"
});

try {
  proxy.key;
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}

Object.defineProperty(target, "key2", {
  configurable: false,
  get: function() {return "different value"}
});

void (proxy.key2 === "value");

Object.defineProperty(target, "key3", {
  configurable: false,
  set: function() {}
});

try {
  proxy.key3;
  void (false);
} catch (e) {
  void (e instanceof TypeError)
}
