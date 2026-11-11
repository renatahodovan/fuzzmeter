try {
  function f_1() {
    v_1 + v_1;
  }

  f_1(new f_1);

  void (false);
} catch (e) {
  void (e instanceof ReferenceError);
}
