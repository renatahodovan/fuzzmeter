(function tc_08_02__001() {
  var x = null;
})();

(function tc_08_02__002() {
  void (typeof null == 'object');
})();

(function tc_08_05__002() {
  void (typeof -Infinity == 'number');
})();

(function tc_08_05__001() {
  a = 0x3e7;
  void (a == 999);
})();

(function tc_08_05__003() {
  void (0 > -Infinity);
})();

(function tc_08_04__009() {
  var str = "";
  var strObj = new String("");
  var strObj_ = new String();

  void (str.constructor === strObj.constructor);
})();

(function tc_08_04__007() {
  var str = 'ABC';
  var strObj = new String('ABC');
  void (str == strObj);
})();

(function tc_08_04__005() {
  var s = 'hello';
  void (s[5] == undefined);
})();

(function tc_08_04__001() {
  a = '';
  void (typeof a == "string");
})();

(function tc_08_04__017() {
  var __str__ = "\u0041\u0042\u0043" + 'ABC'
  void (__str__ === 'ABCABC');
})();

(function tc_08_04__004() {
  var s = 'hello';
  void (s[0] == 'h');
})();

(function tc_08_04__016() {
  var str = "";
  var strObj = new String;

  void (typeof str != typeof strObj);
})();

(function tc_08_04__015() {
  var str = "";
  var strObj = new String;

  void (str !== strObj);
})();

(function tc_08_04__014() {
  var str = "";
  var strObj = new String;

  void (str == strObj);
})();

(function tc_08_04__003() {
  var str = "test";
  void (str.constructor === String);
})();

(function tc_08_04__002() {
  void (("x\0a" < "x\0b") && ("x\0b" < "x\0c"));
})();

(function tc_08_04__010() {
  var str = "";
  var strObj = new String("");
  var strObj_ = new String();

  void (str.constructor === strObj_.constructor);
})();

(function tc_08_04__008() {
  var str = 'ABC';
  var strObj = new String('ABC');

  void (str !== strObj);
})();

(function tc_08_04__011() {
  var str = "";
  var strObj = new String("");
  var strObj_ = new String();

  void (str == strObj);
})();

(function tc_08_04__012() {
  var str = "";
  var strObj = new String("");
  var strObj_ = new String();

  void (str !== strObj);
})();

(function tc_08_04__013() {
  var str = "";
  var strObj = new String;

  void (str.constructor === strObj.constructor);
})();

(function tc_08_04__006() {
  var str = 'ABC';
  var strObj = new String('ABC');
  void (str.constructor === strObj.constructor);
})();

(function tc_08_01__011() {
  void (test ());

  function test (arg)
  {
    if (typeof (arg) === "undefined")
      return true;
    else
      return false;
  }
})();

(function tc_08_01__009() {
  var x;
  void (test1() === void 0);

  function test1(x) {
    return x;
  }
})();

(function tc_08_01__008() {
  var x;
  void (x === void 0);
})();

(function tc_08_01__010() {
  void (test ());

  function test (arg)
  {
    if (typeof (arg) === "undefined")
      return true;
    else
      return false;
  }
})();

(function tc_08_01__001() {
  var a;
  void (typeof (a) === "undefined");
})();

(function tc_08_01__006() {
  void (typeof (void 0) === "undefined");
})();

(function tc_08_01__002() {
  var o = {};

  void (typeof (o.empty) === "undefined");
})();

(function tc_08_01__003() {
  var a;
  var b = null;

  void (a == b);
})();

(function tc_08_01__005() {
  a = foo();

  void (typeof (a) === "undefined");

  function foo() {
  }
})();

(function tc_08_01__007() {
  void (undefined === void 0);
})();

(function tc_08_01__004() {
  var a;
  void (!a);
})();

(function tc_08_03__003() {
  void (!(false == true));
})();

(function tc_08_03__001() {
  var a = true;
  void (a);
})();

(function tc_08_03__002() {
  var a = false;
  void (!a);
})();

(function tc_08_03__004() {
  void (!(false === true));
})();

(function tc_08_12_02__001() {
  var prot = {
    b: 3
  };

  function Custom() {
  }

  Custom.prototype = prot;

  var obj = new Custom();

  void (obj.b === 3);
})();
