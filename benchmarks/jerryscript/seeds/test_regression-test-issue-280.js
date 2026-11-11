function check_reference_error (s) {
  try {
    eval (s);
    void (false);
  } catch (e) {
    void (e instanceof ReferenceError);
  }
}

check_reference_error ('v_0 = {0: delete 3. instanceof foo() ^ {} }');
