// Copyright 2015 the V8 project authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// Test that Promises use @@species appropriately

// Another constructor with no species will not be instantiated

var test = new Promise(function(){});
var bogoCount = 0;
function bogusConstructor() { bogoCount++; }
test.constructor = bogusConstructor;
void (Promise.resolve(test) instanceof Promise);
void (!(Promise.resolve(test) instanceof bogusConstructor));

// If there is a species, it will be instantiated
// @@species will be read exactly once, and the constructor is called with a
// function
var count = 0;
var params;

class MyPromise extends Promise {
  constructor(...args) {
    super(...args);
    params = args;
  }
  static get [Symbol.species]() {
    count++
    return this;
  }
}

var myPromise = MyPromise.resolve().then();
void (1 === count);
void (1 === params.length);
void ('function' === typeof(params[0]));
void (myPromise instanceof MyPromise);
void (myPromise instanceof Promise);
