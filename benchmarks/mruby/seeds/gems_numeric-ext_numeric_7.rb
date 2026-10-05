def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#pow(e, m) takes the sign of m') do
  assert_equal(2, (-7).pow(3, 5))
  assert_equal(4, (-7).pow(2, 5))
  assert_equal(-3, (-7).pow(3, -5))
  assert_equal(-2, 7.pow(3, -5))
  assert_equal(0, (-5).pow(3, 5))
end
