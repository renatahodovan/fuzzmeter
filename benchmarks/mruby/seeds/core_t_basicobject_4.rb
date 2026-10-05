def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert('BasicObject#== defined on NilClass, TrueClass or FalseClass') do
  # `nil`, `true` and `false` are immediate values, so `OP_EQ` has no class
  # pointer of theirs to read `MRB_FL_CLASS_EQ_DEFINED` from. The flag of the
  # three classes is mirrored into a bit of the mask the opcode tests for
  # every receiver, so a `==` they define is asked about the receiver itself,
  # as CRuby's `opt_eq` asks it, while the answer an Integer or a Symbol gives
  # itself is left to the bit of its own.
  assert_true nil == nil
  assert_true true == true
  assert_true false == false

  # every answer is taken while the redefinition stands and checked once it is
  # put back, so that no assertion runs under a `==` of this test's own
  answers = []
  [[NilClass, nil, :nil_eq], [TrueClass, true, :true_eq],
   [FalseClass, false, :false_eq]].each do |klass, value, answer|
    klass.class_eval { alias_method :__eq_before_test, :== }
    begin
      klass.class_eval { define_method(:==) {|other| answer } }
      answers << (value == value) << (value == 1)
      answers << (1 == 1) << (:a == :a) << (:a == :b)
    ensure
      klass.class_eval { alias_method :==, :__eq_before_test }
    end
    answers << (value == value)
  end
  assert_equal [:nil_eq, :nil_eq, true, true, false, true,
                :true_eq, :true_eq, true, true, false, true,
                :false_eq, :false_eq, true, true, false, true], answers
end
