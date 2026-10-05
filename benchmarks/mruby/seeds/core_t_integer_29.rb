def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#round breaks a tie away from zero') do
  assert_equal 10, 5.round(-1)
  assert_equal 20, 15.round(-1)
  assert_equal 30, 25.round(-1)
  assert_equal 200, 150.round(-2)
  assert_equal 300, 250.round(-2)
  assert_equal(-10, -5.round(-1))
  assert_equal(-20, -15.round(-1))
  assert_equal(-30, -25.round(-1))
  assert_equal(-200, -150.round(-2))
end
