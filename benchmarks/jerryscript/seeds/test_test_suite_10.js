(function tc_10_03_01__001() {
  a = 10;

  function foo() {
    var b = 20;

    void (a + b === 30);
  }

  foo();
})();
