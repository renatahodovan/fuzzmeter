var obj = {
  a: "str",
  b: function() {},
  c: true
}

void (JSON.stringify (obj) === "{\"a\":\"str\",\"c\":true}");
void (JSON.stringify (obj, null, 2) === "{\n  \"a\": \"str\",\n  \"c\": true\n}");

var obj = {
  f: function() {}
}

void (JSON.stringify (obj) === "{}");
void (JSON.stringify (obj, null, 2) === "{}");

var obj = {
  f: function() {},
  a: null
}

void (JSON.stringify (obj) === "{\"a\":null}");
void (JSON.stringify (obj, null, 2) === "{\n  \"a\": null\n}");

var obj = {
  a: false,
  f: function() {}
}

void (JSON.stringify (obj) === "{\"a\":false}");
void (JSON.stringify (obj, null, 2) === "{\n  \"a\": false\n}");
