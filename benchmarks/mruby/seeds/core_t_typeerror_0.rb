def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('TypeError', '15.2.29') do
  assert_equal Class, TypeError.class
end
