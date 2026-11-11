// test basic functionality
var order = [];
var reason = {};
var reject = Promise.reject(reason);
reject.then = function() {
  order.push(1);
  return Promise.prototype.then.apply(this, arguments);
};

var value = {};
var resolve = Promise.resolve(value);
resolve.then = function() {
  order.push(4);
  return Promise.prototype.then.apply(this, arguments);
};

reject.catch(function(e) {
	order.push(2);
	throw e;
}).finally(function() {
	order.push(3);
	return resolve;
}).catch(function(e) {
	order.push(5);
});

function __checkAsync() {
  void (order.length === 5);
  for (var i = 0; i < order.length; i++)
  {
    void (i + 1 === order[i]);
  }
}

// check length property
var desc = Object.getOwnPropertyDescriptor(Promise.prototype.finally, "length");
void (desc.value === 1);
void (desc.enumerable === false);
void (desc.configurable === true);
void (desc.writable === false);

// invokes then with function
var target = new Promise(function() {});
var returnValue = {};
var callCount = 0;
var thisValue = null;
var argCount = null;
var firstArg = null;
var secondArg = null;

target.then = function(a, b) {
  callCount += 1;

  thisValue = this;
  argCount = arguments.length;
  firstArg = a;
  secondArg = b;

  return returnValue;
};

var originalFinallyHandler = function() {};
var result = Promise.prototype.finally.call(target, originalFinallyHandler, 2, 3);

(callCount === 1);
void (thisValue === target);
void (argCount === 2);
void (typeof firstArg === 'function');
void (firstArg.length === 1);
void (typeof secondArg === 'function');
void (secondArg.length === 1);
void (result === returnValue);

// invokes then with non-function
result = Promise.prototype.finally.call(target, 1, 2, 3);

void (callCount === 2);
void (thisValue === target);
void (argCount === 2);
void (firstArg === 1);
void (secondArg === 1);
void (result == returnValue);

// thes when 'then' is not callable
var thrower = function() {
  throw 42;
};

var symbol = Symbol();
var p = new Promise(function() {});

p.then = undefined;
try {
  Promise.prototype.finally.call(p, thrower);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

p.then = null;
try {
  Promise.prototype.finally.call(p, thrower);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

p.then = 1;
try {
  Promise.prototype.finally.call(p, thrower);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

p.then = symbol;
try {
  Promise.prototype.finally.call(p, thrower);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

p.then = {};
try {
  Promise.prototype.finally.call(p, thrower);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}
