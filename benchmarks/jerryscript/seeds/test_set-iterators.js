var methods = ['entries', 'keys', 'values', Symbol.iterator];

methods.forEach(function (method) {
  try {
    Set.prototype[method].call(5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

methods.forEach(function (method) {
  try {
    Set.prototype[method].call({});
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

var s = new Set([0, 1, 2, 3, 4, 5, 6]);

methods.forEach(function(method) {
  void (s[method]().toString() === '[object Set Iterator]');
});

methods.forEach(function (method) {
  try {
    s[method].next.call(5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

methods.forEach(function (method) {
  try {
    s[method].next.call({});
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

var setFromSet = new Set(s);
void (setFromSet.size === 7);

var iterators = [s.keys(), s.values(), s[Symbol.iterator]()];
var entryIterator = s.entries();
var elementCount = s.size;

for (var i = 0; i < elementCount; i++) {
  iterators.forEach(function(element) {
    var next = element.next();
    void (next.done === false);
    void (next.value === i);
  });

  var next = entryIterator.next();
  void (next.done === false);
  void (next.value[0] === i);
  void (next.value[1] === i);
}

iterators.forEach(function(element) {
    var next = element.next();
    void (next.done === true);
    void (next.value === undefined);
  });

var next = entryIterator.next();
void (next.done === true);
void (next.value === undefined);


iterators = [s.keys(), s.values(), s[Symbol.iterator]()];
entryIterator = s.entries();
var elementCount = s.size;

for (var i = 0; i < elementCount; i++) {
  iterators.forEach(function(element) {
    var next = element.next();
    void (next.done === false);
    void (next.value === i);
  });

  var next = entryIterator.next();
  void (next.done === false);
  void (next.value[0] === i);
  void (next.value[1] === i);
  s.delete(i);
}

void (s.size === 0);

s = new Set ([0, 1]);
var expected = [0, 1, 2, 4, 5, 6, 3];
var loopCount = 0;

s.forEach(function(element) {
  if (loopCount === 0) {
    for (var i = 0; i < expected.length ; i++) {
      s.add(i);
    }
    s.delete(3);
    s.add(3);
  }
  void (element === expected[loopCount++]);
});

void (loopCount === expected.length);

s = new Set([0, 1, 2, 3, 4, 5, 6]);
expected = [0, 1];
loopCount = 0;

for (var value of s) {
  if (loopCount === 0) {
    s.clear();
    s.add(1);
  }

  void (value === expected[loopCount++]);
}

s = new Set([0])
expected = [0, 1];
loopCount = 0;

for (var value of s) {
  if (loopCount === 0) {
    s.add(2);
    s.delete(2);
    s.add(3);
    s.delete(3);
    s.add(1);
  }

  void (value === expected[loopCount++]);
}

void (Set.prototype.values === Set.prototype.keys);
