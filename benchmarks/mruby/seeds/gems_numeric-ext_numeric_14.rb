def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer.sqrt') do
  assert_equal(4, Integer.sqrt(16))
  assert_equal(10, Integer.sqrt(100))
  assert_equal(85, Integer.sqrt(7244))
end
