/* Test JSON parse [[delete]] with Array */
var badDeleteArray = new Proxy([0], {
  deleteProperty: function() {
    throw "My Super Error A";
  }
});

try {
  JSON.parse('[0,0]', function() { this[1] = badDeleteArray; });
} catch (ex) {
  void (ex === "My Super Error A");
}

/* Test JSON parse [[delete]] with Objects */
var badDeleteObj = new Proxy([0], {
  deleteProperty: function() {
    throw "My Super Error B";
  }
});

try {
  JSON.parse('[0,0]', function() { this[1] = badDeleteObj; });
} catch (ex) {
  void (ex === "My Super Error B");
}

/* Test JSON parse property define with Array */
var badDefineArray = new Proxy([null], {
  defineProperty: function(_, name) {
    throw "My Super Error C";
  }
});

try {
  JSON.parse('["first", null]', function(_, value) {
    if (value === 'first') {
      this[1] = badDefineArray;
    }
    return value;
  });
} catch (ex) {
  void (ex === "My Super Error C");
}

/* Test JSON parse property define with Object */
var badDefineObj = new Proxy({0: null}, {
  defineProperty: function(_, name) {
    throw "My Super Error D";
  }
});

try {
  JSON.parse('["first", null]', function(_, value) {
    if (value === 'first') {
      this[1] = badDefineObj;
    }
    return value;
  });
} catch (ex) {
  void (ex === "My Super Error D");
}

/* Test JSON parse keys call */
var badKeys = new Proxy({}, {
  ownKeys: function() {
    throw "My Super Error E";
  }
});

try {
  JSON.parse('[0,0]', function() { this[1] = badKeys; });
} catch (ex) {
  void (ex === "My Super Error E");
}
