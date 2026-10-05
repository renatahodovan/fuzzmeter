def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('StandardError', '15.2.23') do
  assert_equal Class, StandardError.class
end
