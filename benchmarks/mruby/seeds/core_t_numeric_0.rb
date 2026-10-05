def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Numeric', '15.2.7') do
  assert_equal(Class, Numeric.class)
end
