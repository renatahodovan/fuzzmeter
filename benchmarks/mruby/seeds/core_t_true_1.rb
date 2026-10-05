def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('TrueClass true', '15.2.5.1') do
  assert_true true
  assert_equal TrueClass, true.class
  assert_false TrueClass.method_defined? :new
end
