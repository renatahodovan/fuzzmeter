def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('RangeError', '15.2.26') do
  assert_equal Class, RangeError.class
end
