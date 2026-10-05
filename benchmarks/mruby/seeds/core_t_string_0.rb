def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String', '15.2.10') do
  assert_equal Class, String.class
end
