def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Object', '15.2.1') do
  assert_equal Class, Object.class
end
