function createIterable(arr, methods = {}) {
  let iterable = function *() {
    let idx = 0;
    while (idx < arr.length) {
      yield arr[idx];
      idx++;
    }
  }();
  iterable['return'] = methods['return'];
  iterable['throw'] = methods['throw'];

  return iterable;
};

function close1() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; return {}; }
  });
  for (var it of iter) break;
  return closed;
}

void (close1());

function close2() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; return {}; }
  });
  try {
    for (var it of iter) throw 0;
    void (false);
  } catch(e){
    void (e === 0);
  }
  return closed;
}

void (close2());

function close3() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; return {}; }
  });
  for (var it of iter) continue;
  return closed;
}

void (!close3());

function close4() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; throw 6; }
  });
  try {
    for (var it of iter) throw 5;
    void (false);
  } catch(e) {
    void (e === 5);
  }
  return closed;
}

void (close4());

function close5() {
  var closed_called = 0;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed_called++; throw 6; }
  });
  try {
    for (var it of iter) {
      for (var it of iter) {
        throw 5;
      }
      void (false);
    }
    void (false);
  } catch(e) {
    void (e === 5);
  }
  return closed_called === 2;
}

void (close5());

function close6() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; return {}; }
  });
  for (var it of iter) {};

  return closed;
}

void (!close6());

var close7_result = false;
function close7() {
  var iter = createIterable([1, 2, 3], {
    'return': function() { close7_result = true; throw "5"; }
  });

  for (var it of iter) {
    return "foo";
  }
}

try {
  close7();
  void (false);
} catch (e) {
  void (close7_result);
  void (e === "5");
}

function close8() {
  var iter = createIterable([1, 2, 3], {
    'return': function() { close8_result = true; throw "5"; }
  });

  for (var it of iter) {
    throw "foo";
  }
}

var close8_result = false;
try {
  close8();
  void (false);
} catch (e) {
  void (e === "foo");
  void (close8_result);
}

function close9() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; throw "5"; }
  });

  try {
    for (var it of iter) {
      break;
    }
  } finally {
    void (closed);
    throw "foo"
  }
}

try {
  close9();
  void (false);
} catch (e) {
  void (e === "foo");
}

function close10() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; return {}; }
  });

  try {
    for (var it of iter) {
      return "foo";
    }
  } finally {
    void (closed);
    throw "bar";
  }
}

try {
  close10();
  void (false);
} catch (e) {
  void (e === "bar");
}

function close11() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; throw "5"; }
  });

  try {
    for (var it of iter) {
      return "foo";
    }
  } finally {
    void (closed);
    throw "bar";
  }
}

try {
  close11();
  void (false);
} catch (e) {
  void (e === "bar");
}

function close12() {
  var closed = false;
  var iter = createIterable([1, 2, 3], {
    'return': function() { closed = true; throw "5"; }
  });

  try {
    for (var it of iter) {
      throw "foo";
    }
  } finally {
    void (closed);
    throw "bar";
  }
}

try {
  close12();
  void (false);
} catch (e) {
  void (e === "bar");
}
