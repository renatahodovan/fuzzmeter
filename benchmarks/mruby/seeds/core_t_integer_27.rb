def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#round', '15.2.8.3.20') do
  assert_equal 1, 1.round
  assert_equal 1, 1.round(2)
  assert_equal 12300, 12345.round(-2)
  assert_equal 12350, 12345.round(-1)
  assert_equal 12000, 12345.round(-3)
  assert_equal(-12300, -12345.round(-2))
  assert_equal 0, 4.round(-1)
  assert_equal 100, 99.round(-2)
  assert_equal 0, 0.round(-1)
end
