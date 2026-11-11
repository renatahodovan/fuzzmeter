// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// test basic funcionality
function Monster() {
  this.eyeCount = 4;
}

var handler = {
  set(obj, prop, value) {
    if (prop == 'eyeCount') {
      obj[prop] = value;
    } else {
      obj[prop] = "foo";
    }
  }
};

var monster = new Monster();
var proxy = new Proxy(monster, handler);

proxy.eyeCount = 1;
proxy.foo = "bar";

void (monster.eyeCount === 1);
void (monster.foo === "foo");

var target = { foo: "foo"};
var handler = {
  set: function(obj, prop, value) {
    obj[prop] = "";
  }
};
var proxy = new Proxy(target, handler);

proxy.foo = 12;
void (target.foo === "");

var properties = ["bla", "0", 1, Symbol(), {[Symbol.toPrimitive]() {return "a"}}];

var target = {};
var handler = {};
var proxy = new Proxy(target, handler);

// test when property does not exist on target
/* TODO: Enable these tests when Proxy.[[GetOwnProperty]] has been implemented
for (var p of properties) {
  proxy.p = 42;
  assert(target.p === 42);
}

// test when property exists as writable data on target
for (var p of properties) {
  Object.defineProperty(target, p, {
    writable: true,
    value: 24
  });

  proxy.p = 42;
  assert(target.p === 42);
}
*/
// test when target is a proxy
var target = {};
var handler = {
  set(obj, prop, value) {
    obj[prop] = value;
  }
};

var proxy = new Proxy(target, handler);
var proxy2 = new Proxy(proxy, handler);

proxy2.prop = "foo";

void (target.prop === "foo");

// test when handler is null
var target = {};
var handler = {
  set(obj, prop, value) {
    obj[prop] = value;
  }
};

var revocable = Proxy.revocable (target, {});
var proxy = revocable.proxy;
revocable.revoke();

try {
  proxy.prop = 42;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// test when invariants gets violated
var target = {};
var handler = { set() {return 42} };
var proxy = new Proxy(target, handler);

Object.defineProperty(target, "key", {
  configurable: false,
  writable: false,
  value: 0
});

try {
  proxy.key = 600;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

Object.defineProperty(target, "key2", {
  configurable: false,
  set: undefined
});

try {
  proxy.key2 = 500;
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* Setting a new property should be configurable, enumerable, and writable by default
 * over a proxy.
 */
var setPropProxy = new Proxy({}, {});
setPropProxy["alma"] = 3;

var desc = Object.getOwnPropertyDescriptor(setPropProxy, "alma");

void (desc.writable === true);
void (desc.enumerable === true);
void (desc.configurable === true);
void (desc.value === 3);
