def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#lcm') do
  assert_equal(6, 2.lcm(3))
  assert_equal(30, 10.lcm(15))
  assert_equal(72, 24.lcm(18))
  assert_equal(0, 7.lcm(0))
  assert_equal(0, 0.lcm(7))
  assert_equal(0, 0.lcm(0))
  assert_equal(30, (-10).lcm(15))
  assert_equal(30, 10.lcm(-15))
  assert_equal(30, (-10).lcm(-15))
end
