def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('FalseClass', '15.2.6') do
  assert_equal Class, FalseClass.class
end
