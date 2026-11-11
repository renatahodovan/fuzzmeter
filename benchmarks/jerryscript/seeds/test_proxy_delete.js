// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = {};
var handler = { deleteProperty (target) {
  throw 42;
}, get (object, propName) {
  if (propName == "length") {
    return 5;
  }
}};

var proxy = new Proxy(target, handler);

var a = 5;

// ecma_op_delete_binding
with (proxy) {
  delete a
}

try {
  // 22.1.3.16.6.e
  Array.prototype.pop.call(proxy);
  void (false);
} catch (e) {
  void (e === 42);
}

// test basic functionality
var target = {foo: "bar"};
var handler = {
  deleteProperty(obj, prop) {
    delete obj[prop];
  }
}

var proxy = new Proxy(target, handler);

void (target.foo === "bar")
void (proxy.foo === "bar");

void (delete proxy.foo === false);

void (target.foo === undefined);
void (proxy.foo === undefined);

void (target.bar === undefined);
void (delete proxy.bar == false);
void (target.bar === undefined);

var handler2 = {
  deleteProperty(obj, prop) {
    delete obj[prop];
    return true;
  }
}

var proxy = new Proxy(target, handler2);

void (target.bar === undefined);
void (delete proxy.bar == true);
void (target.bar === undefined);

// test with no trap
var target = {1: 42};
var handler = {};
var proxy = new Proxy(target, handler);

void (target[1] === 42)
void (delete proxy[1] === true)
void (target[1] === undefined);

// test with undefined trap
var target = {2: 52};
var handler = { deleteProperty: null};
var proxy = new Proxy(target, handler);

void (target[2] === 52)
void (delete proxy[2] === true)
void (target[2] === undefined);

// test when trap is invalid
var target = {};
var handler = { deleteProperty: true };
var proxy = new Proxy(target, handler);

try {
  delete proxy[0];
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when handler is null
var revocable = Proxy.revocable ({}, {});
var proxy = revocable.proxy;
revocable.revoke();

try {
  delete proxy.foo;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when target is proxy
var target = {prop: "foo"};
var handler = {
  deleteProperty(obj, prop) {
    delete obj[prop];
  }
};

var proxy1 = new Proxy(target, handler);
var proxy2 = new Proxy(proxy1, handler);

void (target.prop === "foo");
void (proxy1.prop === "foo");
void (proxy2.prop === "foo");

delete proxy2.prop;

void (target.prop === undefined);
void (proxy1.prop === undefined);
void (proxy2.prop === undefined);

// tests when invariants gets violated
var target = {};
var handler = {
  deleteProperty(obj, prop) {
    delete obj[prop];
    return true;
  }
};

Object.defineProperty(target, "foo", {
  configurable: false,
  value: "foo"
});

var proxy = new Proxy (target, handler);

try {
  delete proxy.foo;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var trapCalls = 0;
var p = new Proxy({prop: 1}, {
  deleteProperty: function(t, prop) {
    Object.preventExtensions(t);
    trapCalls++;
    return true;
  },
});

try {
  Reflect.deleteProperty (p, "prop");
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

void (trapCalls == 1);
