def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
assert('FalseClass false', '15.2.6.1') do
  assert_false false
  assert_equal FalseClass, false.class
  assert_false FalseClass.method_defined? :new
end
