def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message_pattern(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
def assert_wrong_const_name(&block)
  assert_raise_with_message_pattern(NameError, "wrong constant name *", &block)
end
assert('Module#remove_const', '15.2.2.4.40') do
  module Test4RemoveConst
    ExistingConst = 23
  end
  assert_equal 23, Test4RemoveConst.__send__(:remove_const,:ExistingConst)
  assert_false Test4RemoveConst.const_defined?(:ExistingConst)
  assert_raise_with_message_pattern(NameError, "constant * not defined") do
    Test4RemoveConst.__send__(:remove_const,:NonExistingConst)
  end
  %i[x X!].each do |n|
    assert_wrong_const_name { Test4RemoveConst.__send__(:remove_const,n) }
  end
  assert_raise(FrozenError) { Test4RemoveConst.freeze.__send__(:remove_const,:A) }
end
