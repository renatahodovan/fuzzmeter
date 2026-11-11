// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var target = function () {};
var handler = { construct (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // opfunc_call
  new proxy(5)
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // 22.1.2.3.4.a
  Array.of.call(proxy);
  void (false);
} catch (e) {
  void (e === 42);
}

// test basic functionality
var proxy = new Proxy({},{});

try {
  new proxy();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var proxy2 = new Proxy(proxy, {});

try {
  new proxy2();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var called = false;

function Target() {
  called = true;
  this.property1 = 'value1';
};

Target.prototype = {};
var proxy = new Proxy(Target, {});

void (called === false);

var instance = new proxy();

void (called === true);
void ('value1' === instance.property1);
void (Target.prototype === Object.getPrototypeOf(instance));

var proxy2 = new Proxy(proxy, {});
called = false;
var instance2 = new proxy2();

void (called === true);
void ('value1' === instance2.property1);
void (Target.prototype === Object.getPrototypeOf(instance));

function Target2(a, b) {
  this.sum = a + b;
};
var handler = {
  construct(t, c, args) {
      return { sum: 42 };
  }
};
var proxy = new Proxy(Target2, handler);
void ((new proxy(1, 2)).sum === 42);

function Target3(arg1, arg2) {
  this.arg1 = arg1;
  this.arg2 = arg2;
}
var seen_target, seen_arguments, seen_new_target;
var handler = {
  construct(target, args, new_target) {
    seen_target = target;
    seen_arguments = args;
    seen_new_target = new_target;
    return Reflect.construct(target, args, new_target);
  }
}
var proxy = new Proxy(Target3, handler);
var instance = new proxy('a', 'b');

void (Target3 === seen_target);
void (JSON.stringify(seen_arguments) === '["a","b"]');
void (proxy === seen_new_target);
void ('a' === instance.arg1);
void ('b' === instance.arg2);

var instance2 = Reflect.construct(proxy, ['a1', 'b1'], Array);
void (Target3 === seen_target);
void (JSON.stringify(seen_arguments) === '["a1","b1"]');
void (Array === seen_new_target);
void ('a1'=== instance2.arg1);
void ('b1' === instance2.arg2);

var p = new Proxy(function() {}, {
  construct: function(target, argumentsList, newTarget) {
    throw 42;
  }
});

try {
  new p();
  void (false);
} catch (e) {
  void (e === 42);
}

// test when invariants gets violated
var p = new Proxy(function() {}, {
  construct: function(target, argumentsList, newTarget) {
    return 1;
  }
});

try {
  new p();
  void (false);
} catch (e) {
  void (e instanceof TypeError); 
}

var p = new Proxy({}, {
  construct: function(target, argumentsList, newTarget) {
    return {};
  }
});

try {
  new p();
  void (false);
} catch (e) {
  void (e instanceof TypeError); 
}
