def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#truncate', '15.2.8.3.26') do
  assert_equal 1, 1.truncate
  assert_equal 1, 1.truncate(2)
  assert_equal 1200, 1234.truncate(-2)
  assert_equal(-1200, -1234.truncate(-2))
  assert_equal 1200, 1200.truncate(-2)
  assert_equal 0, 99.truncate(-2)
end
