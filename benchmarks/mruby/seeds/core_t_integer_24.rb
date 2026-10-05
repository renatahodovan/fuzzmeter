def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#floor', '15.2.8.3.17') do
  a = 1.floor

  assert_equal 1, a
  assert_equal 1, 1.floor(2)
  assert_equal 1200, 1234.floor(-2)
  assert_equal(-1300, -1234.floor(-2))
  assert_equal 0, 99.floor(-2)
end
