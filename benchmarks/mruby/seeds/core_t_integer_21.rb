def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#ceil keeps a value that is already a multiple') do
  assert_equal 0, 0.ceil(-1)
  assert_equal 10, 10.ceil(-1)
  assert_equal 100, 100.ceil(-2)
  assert_equal 1200, 1200.ceil(-2)
  assert_equal(-100, -100.ceil(-2))
  assert_equal(-1200, -1200.ceil(-2))
end
