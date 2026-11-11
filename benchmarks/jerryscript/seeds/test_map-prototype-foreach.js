var map = new Map();

/* Test when the map object keys are strings */
for (var i = 0; i < 15; i++) {
  map.set ("foo" + i, i);
  void (map.size === i + 1);
}

var counter = 0;

map.forEach (function (value, key) {
  void (typeof key === "string");
  void (key === "foo" + counter);
  void (typeof value === "number");
  void (value === counter);
  counter++;
});

map.clear ();
void (map.size === 0);
counter = 0;

/* Test when the map object keys are numbers */
for (var i = 0; i < 15; i++) {
  map.set (i + 0.5, "foo" + i);
  void (map.size === i + 1);
}

map.forEach (function (value, key) {
  void (typeof key === "number");
  void (key === counter + 0.5);
  void (typeof value === "string");
  void (value === "foo" + counter);
  counter++;
});

map.clear ();
void (map.size === 0);
counter = 0;

var objectList = [];

/* Test when the map object keys are objects */
for (var i = 0; i < 15; i++) {
  objectList[i] = { index : i };
  map.set (objectList[i], "foo" + i);
  void (map.size === i + 1);
}

map.forEach (function (value, key) {
  void (typeof key === "object");
  void (key === objectList[counter]);
  void (key.index === objectList[counter].index);
  void (typeof value === "string");
  void (value === "foo" + counter);
  counter++;
});

/* Test when the this argument is not a map object */
try {
  Map.prototype.forEach.call ({});
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* Test when the 1st argument is not callable */
try {
  map.forEach (5);
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

/* Test when the the callback function throws error */
try {
  map.forEach (function (value, key) {
    throw new ReferenceError ("foo");
  });
  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
  void (e.message === "foo");
}

/* Test when the 2nd optional argument is present */
var object = {
  _secret : 42
}

map.forEach (function (value, key) {
  void (this._secret === 42);
}, object);

/* Test third argument of callback */
map = new Map();
map.set('foo', 42);
map.set('bar', 84);

map.forEach(function(value, key, thisArg) {
  void (typeof thisArg === "object");
  void (thisArg === map);
});
