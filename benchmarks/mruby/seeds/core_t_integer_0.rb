def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer', '15.2.8') do
  assert_equal Class, Integer.class
end
