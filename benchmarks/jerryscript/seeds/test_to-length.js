function compareArray(a, b) {
  if (b.length !== a.length) {
    return false;
  }

  for (var i = 0; i < a.length; i++) {
    if (b[i] !== a[i]) {
      return false;
    }
  }
  return true;
}

// concat
(function() {
  try {
    Array.prototype.concat.call({}, {[Symbol.isConcatSpreadable]: true, length : 2 **53 - 1})
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  try {
    Array.prototype.concat.call([1, 2, 3, 4], {[Symbol.isConcatSpreadable]: true, length : 2 **53 - 4})
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
})();

// fill
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo'}
  Array.prototype.fill.call(obj, 'bar', 2 ** 53 - 5)

  void (obj[2 ** 53 - 5] === 'bar');
  void (obj[2 ** 53 - 4] === 'bar');
  void (obj[2 ** 53 - 3] === 'bar');
  void (obj[2 ** 53 - 2] === 'bar');

  obj = { length: 2 ** 53 + 2, [2 ** 53 - 2] : 'foo'}
  Array.prototype.fill.call(obj, 'bar', 2 ** 53 - 2)

  void (obj[2 ** 53 - 2] === 'bar');
  void (obj[2 ** 53 - 1] === undefined);
})();

// includes
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo'}
  void (Array.prototype.includes.call(obj, 'foo', 2 ** 53 - 10) === true);

  var obj = { length: 2 ** 53 - 1, [2 ** 53 + 5] : 'foo'}
  void (Array.prototype.includes.call(obj, 'foo', 2 ** 53 - 10) === false);
})();

// indexOf
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo'}
  void (Array.prototype.indexOf.call(obj, 'foo', 2 ** 53 - 10) === 2 ** 53 - 5);

  var obj = { length: 2 ** 53 - 1, [2 ** 53 + 5] : 'foo'}
  void (Array.prototype.indexOf.call(obj, 'foo', 2 ** 53 - 10) === -1);
})();

// lastIndexOf
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo', [2 ** 53 - 6] : 'foo'}
  void (Array.prototype.lastIndexOf.call(obj, 'foo', 2 ** 53 - 2) === 2 ** 53 - 5);

  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo', [2 ** 53 - 6] : 'foo'}
  void (Array.prototype.lastIndexOf.call(obj, 'foo', 10) === -1);
})();


// pop
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 2] : 'foo', [2 ** 53 - 3] : 'bar'}
  void (Array.prototype.pop.call(obj) === 'foo');
  void (obj.length === 2 ** 53 - 2);

  void (Array.prototype.pop.call(obj) === 'bar');
  void (obj.length === 2 ** 53 - 3);
})();

// push
(function() {
  var obj = { length: 2 ** 53 - 1 };
  try {
    Array.prototype.push.call(obj, 'foo');
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }

  var obj = { length: 2 ** 53 - 2, [2 ** 53 - 3] : 'foo'}

  void (Array.prototype.push.call(obj, 'bar') === 2 ** 53 - 1);
  void (obj.length === 2 ** 53 - 1);
})();

// slice
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo', [2 ** 53 - 2] : 'bar'};
  var sliced = Array.prototype.slice.call(obj, 2 ** 53 - 10);
  void (compareArray(sliced, [,,,,,'foo',,,'bar']));

  var sliced = Array.prototype.slice.call(obj, 2 ** 53 - 8, 2 ** 53 - 4);
  void (compareArray(sliced, [,,,'foo',]));
})();

// splice
(function() {
  var obj = { length: 2 ** 53 - 1, [2 ** 53 - 5] : 'foo', [2 ** 53 - 2] : 'bar'};
  var spliced = Array.prototype.splice.call(obj, 2 ** 53 - 10, 5, '1', '2', '3', '4');
  void (compareArray(spliced, [,,,,,]));
  void (obj.length === 2 ** 53 - 2);
  void (obj[2 ** 53 - 3] === 'bar');
  void (obj[2 ** 53 - 6] === 'foo');
  void (obj[2 ** 53 - 7] === '4');
  void (obj[2 ** 53 - 8] === '3');
  void (obj[2 ** 53 - 9] === '2');
  void (obj[2 ** 53 - 10] === '1');
})();

// unshift
(function() {
  var obj = { length: 2 ** 53 - 1 };
  try {
    Array.prototype.unshift.call(obj, 'foo');
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
})();
