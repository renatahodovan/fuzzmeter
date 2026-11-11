// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// error checks
var target = {};
var handler = { isExtensible (target) {
  throw 42;
}};

var proxy = new Proxy(target, handler);

try {
  // 7.3.15
  Object.isFrozen(proxy)
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // 7.3.15
  Object.isSealed(proxy)
  void (false);
} catch (e) {
  void (e === 42);
}

try {
  // 7.2.5
  Object.isExtensible(proxy)
  void (false);
} catch (e) {
  void (e === 42);
}

// no trap
var target = {};
var handler = {};
var proxy = new Proxy(target, handler);
void (Object.isExtensible(target) === true)
void (Object.isExtensible(proxy) === true);
Object.preventExtensions(target);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);

// undefined trap
var target = {};
var handler =  { isExtensible: null };
var proxy = new Proxy(target, handler);
void (Object.isExtensible(target) === true)
void (Object.isExtensible(proxy) === true);
Object.preventExtensions(target);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);

// invalid trap
var target = {};
var handler =  { isExtensible: true };
var proxy = new Proxy(target, handler);

try {
  Object.isExtensible(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError); 
}

// valid trap
var target = { prop1: true };
var handler = {
  isExtensible(target) {
    target.prop1 = false;
    return Object.isExtensible(target);
  }
};

var proxy = new Proxy(target, handler);
void (Object.isExtensible(proxy) === true);
void (target.prop1 === false);
Object.preventExtensions(target);
void (Object.isExtensible(target) === false);
void (Object.isExtensible(proxy) === false);

// trap result is invalid
var target = {};
var handler = {
  isExtensible(target) {
    return false;
  }
};

var proxy = new Proxy(target, handler);

try {
  Object.isExtensible(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// handler is null
var target = {};
var handler = { 
  isExtensible (target) {
    return Object.isExtensible(target);
  }
};

var revocable = Proxy.revocable (target, {});
var proxy = revocable.proxy;
revocable.revoke();

try {
  Object.isExtensible(proxy);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

// proxy within proxy
var target = {};
var handler1 = {
  isExtensible(target) {
    return Object.isExtensible(target);
  }
};

var handler2 = {
  isExtensible(target) {
    return false;
  }
};

var proxy = new Proxy(target, handler1);
var proxy2 = new Proxy(proxy, handler1);
void (Object.isExtensible(proxy2) === true);

var proxy3 = new Proxy(proxy, handler2);

try {
  Object.isExtensible(proxy3);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

var proxy4 = new Proxy(proxy2, handler1);
Object.preventExtensions(target);
void (Object.isExtensible(proxy4) === false);
