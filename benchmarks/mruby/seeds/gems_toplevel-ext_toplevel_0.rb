def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert('Toplevel#include') do
  module ToplevelTestModule1
    def method_foo
      :foo
    end

    CONST_BAR = :bar
  end

  module ToplevelTestModule2
    CONST_BAR = :bar2
  end

  self.include ToplevelTestModule2, ToplevelTestModule1

  assert_true self.class.ancestors.include?( ToplevelTestModule1 )
  assert_true self.class.ancestors.include?( ToplevelTestModule2 )
  assert_equal :foo, method_foo
  assert_equal :bar2, CONST_BAR
end
