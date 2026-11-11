var methods = ['entries', 'keys', 'values', Symbol.iterator];

methods.forEach(function (method) {
  try {
    Map.prototype[method].call(5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

methods.forEach(function (method) {
  try {
    Map.prototype[method].call({});
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

var testArray = [{0: '0', 1: 0},
                 {0: '1', 1: 1},
                 {0: '2', 1: 2},
                 {0: '3', 1: 3},
                 {0: '4', 1: 4},
                 {0: '5', 1: 5},
                 {0: '6', 1: 6}];

var m = new Map(testArray);

methods.forEach(function(method) {
  void (m[method]().toString() === '[object Map Iterator]');
});

methods.forEach(function (method) {
  try {
    m[method].next.call(5);
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

methods.forEach(function (method) {
  try {
    m[method].next.call({});
    void (false);
  } catch (e) {
    void (e instanceof TypeError);
  }
});

var entryIterators = [m.entries(), m[Symbol.iterator]()];
var keyIterator = m.keys();
var valueIterator = m.values();
var elementCount = m.size;

for (var i = 0; i < elementCount; i++) {
  entryIterators.forEach(function(element) {
    var next = element.next();
    void (next.done === false);
    void (next.value[0] === '' + i);
    void (next.value[1] === i);
  });

  var next = keyIterator.next();
  void (next.done === false);
  void (next.value === '' + i);

  var next = valueIterator.next();
  void (next.done === false);
  void (next.value === i);
}

entryIterators.forEach(function(element) {
  var next = element.next();
  void (next.done === true);
  void (next.value === undefined);
});

var next = keyIterator.next();
void (next.done === true);
void (next.value === undefined);

next = valueIterator.next();
void (next.done === true);
void (next.value === undefined);

var entryIterators = [m.entries(), m[Symbol.iterator]()];
var keyIterator = m.keys();
var valueIterator = m.values();
var elementCount = m.size;

for (var i = 0; i < elementCount; i++) {
  entryIterators.forEach(function(element) {
    var next = element.next();
    void (next.done === false);
    void (next.value[0] === '' + i);
    void (next.value[1] === i);
  });

  var next = keyIterator.next();
  void (next.done === false);
  void (next.value === '' + i);

  var next = valueIterator.next();
  void (next.done === false);
  void (next.value === i);
  m.delete('' + i);
}

void (m.size === 0);

m = new Map(testArray);
var loopCount = 0;
var expected = [{0: '0', 1: 0},
                {0: '2', 1: 2},
                {0: '4', 1: 4},
                {0: '6', 1: 6},
                {0: '1', 1: 1},
                {0: '3', 1: 3},
                {0: '5', 1: 5}]

m.forEach(function(value, key) {
  if (loopCount === 0) {
    for (i = 0; i < testArray.length; i++) {
      if (i % 2) {
        m.delete(testArray[i][0]);
        m.set(testArray[i][0], testArray[i][1]);
      }
    }
  }

  void (key === expected[loopCount][0]);
  void (value === expected[loopCount][1]);

  loopCount++;
});

void (loopCount === expected.length);

loopCount = 0;
expected = [{0: '0', 1: 0},
            {0: '1', 1: 1}];

for (var [key, value] of m) {
  if (loopCount === 0) {
    m.clear();
    m.set('1', 1);
  }

  void (key === expected[loopCount][0]);
  void (value === expected[loopCount][1]);

  loopCount++;
}

m = new Map(testArray);
loopCount = 0;

for (var [key, value] of m) {
  if (loopCount === 0) {
    m.delete('' + testArray.length - 1);
  }

  void (key === '' + loopCount);
  void (value === loopCount);

  loopCount++;
}
