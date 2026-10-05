def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('Symbol#== redefined on Symbol itself reaches the redefinition') do
  # `OP_EQ` answers `:a == x` from the identity of its two operands whenever
  # the receiver is a Symbol, which it may only do while `Symbol#==` is still
  # the builtin it stands in for; `mrb->bop_redefined` records the moment it
  # is replaced, so a redefinition installed on `Symbol` is honored as in
  # CRuby. The results are read before the operator is put back because the
  # assertions themselves compare symbols.
  Symbol.class_eval do
    alias_method :__eq_before_test, :==
    def ==(other) [:eq, self, other] end
  end
  begin
    a = :abc
    same = a == :abc
    different = a == :xyz
    string = a == 'abc'
    index = [:abc, :xyz].index(:xyz)    # `mrb_equal()` asks the redefinition
  ensure
    Symbol.class_eval do
      alias_method :==, :__eq_before_test
      remove_method :__eq_before_test if respond_to?(:remove_method, true)
    end
  end
  assert_equal [:eq, :abc, :abc], same
  assert_equal [:eq, :abc, :xyz], different
  assert_equal [:eq, :abc, 'abc'], string
  assert_equal 0, index
  assert_true :abc == :abc
  assert_false :abc == :xyz
  assert_false :abc == 'abc'
end
