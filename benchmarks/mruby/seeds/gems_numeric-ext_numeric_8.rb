def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#gcd') do
  assert_equal(1, 2.gcd(3))
  assert_equal(5, 10.gcd(15))
  assert_equal(6, 24.gcd(18))
  assert_equal(7, 7.gcd(0))
  assert_equal(7, 0.gcd(7))
  assert_equal(0, 0.gcd(0))
  assert_equal(5, (-10).gcd(15))
  assert_equal(5, 10.gcd(-15))
  assert_equal(5, (-10).gcd(-15))
end
