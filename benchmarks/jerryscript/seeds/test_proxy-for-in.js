// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

var handlerBoolean = {
  ownKeys: function() { return true; },
}
var boolProxy = new Proxy({}, handlerBoolean);

try {
  for (var a in boolProxy) {
    // This should never be called.
    void (false);
  }

  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}


var handlerSymbol = {
  ownKeys: function() { return Symbol("alma"); },
}
var symbolProxy = new Proxy({}, handlerSymbol);

try {
  for (var a in symbolProxy) {
    // This should never be called.
    void (false);
  }

  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}


var handlerNumber = {
  ownKeys: function() { return 1; },
}
var numberProxy = new Proxy({}, handlerNumber);

try {
  for (var a in numberProxy) {
    // This should never be called.
    void (false);
  }

  void (false);
} catch (ex) {
  void (ex instanceof TypeError);
}


var handlerObject = {
  ownKeys: function() { return {}; },
}
var objectProxy = new Proxy({}, handlerObject);

for (var a in objectProxy) {
  // This should never be called.
  void (false);
}
