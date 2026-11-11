(function tc_24_01_02__010() {
  var a = new ArrayBuffer(NaN);
  void (a.byteLength === 0);
})();

(function tc_24_01_02__009() {
  var a = new ArrayBuffer(undefined);
  void (a.byteLength === 0);
})();

(function tc_24_01_02__012() {
  var name = "";
  try
  {
    var a = new ArrayBuffer(-1.9);
  }
  catch (e)
  {
    name = e.name;
  }

  void (name === "RangeError");
})();

(function tc_24_01_02__003() {
  var a = new ArrayBuffer("5");
  void (typeof a === 'object');
  void (a.byteLength === 5);
})();

(function tc_24_01_02__013() {
  var name = "";
  try
  {
    var a = new ArrayBuffer(Math.pow(2, 32) - 1);
  }
  catch (e)
  {
    name = e.name;
  }

  void (name === "RangeError");
})();

(function tc_24_01_02__002() {
  var a = new ArrayBuffer(5);
  void (typeof a === 'object');
  void (a.byteLength === 5);
})();

(function tc_24_01_02__007() {
  var a = new ArrayBuffer("string");
  void (a.byteLength === 0);
})();

(function tc_24_01_02__006() {
  var a = new ArrayBuffer(5.5);
  void (a.byteLength === 5);
})();

(function tc_24_01_02__004() {
  var name = "";

  try
  {
    var a = ArrayBuffer();
  }
  catch (e)
  {
    name = e.name;
  }

  void (name === "TypeError");
})();

(function tc_24_01_02__005() {
  void (ArrayBuffer.length === 1);
})();

(function tc_24_01_02__001() {
  var a = new ArrayBuffer();
  void (typeof a === 'object');
  void (a.byteLength === 0);
})();

(function tc_24_01_02__008() {
  var obj = {};
  var a = new ArrayBuffer(obj);
  void (a.byteLength === 0);
})();

(function tc_24_01_02__011() {
  var a = new ArrayBuffer(-0.3);
  void (a.byteLength === 0);

  var b = new ArrayBuffer(-0.9);
  void (b.byteLength === 0);
})();

(function tc_24_01_04__002() {
  var a = new ArrayBuffer(5);
  void (a.byteLength === 5);
})();

(function tc_24_01_04__006() {
  var a = new ArrayBuffer(5);
  var b = a.slice (3, 2);
  void (b.byteLength === 0);
})();

(function tc_24_01_04__001() {
  void (ArrayBuffer.prototype.constructor === ArrayBuffer);
})();

(function tc_24_01_04__004() {
  var a = new ArrayBuffer(5);
  var b = a.slice (1, 3);
  void (b.byteLength === 2);
})();

(function tc_24_01_04__003() {
  var a = new ArrayBuffer(5);
  a.byteLength = 10;
  void (a.byteLength === 5);
})();

(function tc_24_01_04__007() {
  var a = new ArrayBuffer(5);
  var b = a.slice();
  void (b.byteLength === 5);
})();

(function tc_24_01_04__005() {
  var a = new ArrayBuffer(5);
  var b = a.slice(1, -2);
  void (b.byteLength === 2);
})();

(function tc_24_01_03__001() {
  void (typeof ArrayBuffer.prototype === 'object');
})();
