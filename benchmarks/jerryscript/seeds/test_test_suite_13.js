(function tc_13__012() {
  function foo(a, b, c, d) {
    var deleted = true;
    for (i = 0; i < arguments.length; i++)
    {
      delete arguments[i];
      deleted = deleted && (typeof (arguments[i]) === "undefined");
    }
    return deleted;
  }

  void (foo("A", "F", 1, true) === true);
})();

(function tc_13__005() {
  var foo = 1;

  void (foo === 1);

  function foo()
  {
      return 1;
  }
})();

(function tc_13__013() {
  function foo(arguments) {
    return arguments;
  }

  void (foo(1) === 1);
})();

(function tc_13__010() {
  function foo() {
    return 1;
  }
  var object = new Object;
  object.fun = foo;

  void (object.fun() === 1);
})();

(function tc_13__001() {
  var b = 1;
  for (var i = 1; i < 10; ++i)
  {
    b *= i;
  }
  var c = b;

  void (c == 362880);
})();

(function tc_13__007() {
  function foo(arg) {
    return ++arg;
  }

  void (foo(1) === 2);
})();

(function tc_13__008() {
  function foo(params) {
    return arguments.length;
  }

  void (foo(1, 'e', true, 5) === 4);
})();

(function tc_13__003() {
  void (function (param1, param2) {
    return 1;
  }(true, "blah") === 1);
})();

(function tc_13__011() {
  function foo(param1) {
    return delete arguments;
  }

  void (!foo("param"));
})();

(function tc_13__002() {
  function foo() {
    return 1;
  }

  void (foo() === 1);
})();

(function tc_13__009() {
  var check = typeof (foo) === "function";

  var foo = 1;

  check = check && (foo === 1);

  function foo() {
    return 1;
  }

  void (check);
})();

(function tc_13__006() {
  function foo() {
  }

  void (foo() === undefined);
})();

(function tc_13__004() {
  function foo() {
  }

  void (typeof foo === "function");
})();

(function tc_13_01__001() {
  function arguments (param) {
    return true;
  }
  void (arguments ());
})();

(function tc_13_02__001() {
  var foo = function () {
    this.caller = 123;
  };
  var f = new foo();
  void (f.caller === 123);
})();

(function tc_13_02__007() {
  var obj = new function foo()
  {
    this.prop = 1;
  };

  void (obj.prop === 1);
})();

(function tc_13_02__003() {
  function foo(arg) {
    arg.prop = 3;
  }
  var obj = new Object();
  foo(obj);

  void (obj.prop === 3);
})();

(function tc_13_02__006() {
  function foo() {
    return;
  }

  void (foo() === undefined);
})();

(function tc_13_02__004() {
  function foo(arg) {
    arg += 3;
  }

  var num = 1;
  foo(num);

  void (num === 1);
})();

(function tc_13_02__005() {
  function foo() {
    return null;
  }

  void (foo() === null);
})();

(function tc_13_02__008() {
  function func() {
  }

  void (Function.prototype.isPrototypeOf(func));
})();
