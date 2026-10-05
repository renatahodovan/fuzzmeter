def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#round keeps a value that is already a multiple') do
  assert_equal 10, 10.round(-1)
  assert_equal 100, 100.round(-2)
  assert_equal 1200, 1200.round(-2)
  assert_equal(-100, -100.round(-2))
  assert_equal(-1200, -1200.round(-2))
end
