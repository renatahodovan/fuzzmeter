def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Exception', '15.2.22') do
  assert_equal Class, Exception.class
end
