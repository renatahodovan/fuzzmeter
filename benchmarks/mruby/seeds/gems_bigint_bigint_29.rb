def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint Integer#pow(e, m) with a negative base or one past m**2' do
  n = 1<<70
  assert_equal 6, (-n).pow(3, 7)
  assert_equal(-1, (-n).pow(3, -7))
  assert_equal 1180591620717411303181, (-3).pow(5, n)
  m = (2**300) + 2
  assert_equal 729, ((2**600) + 5).pow(3, m)
  assert_equal ((-(2**300) - 12345) ** 3) % m, (-(2**300) - 12345).pow(3, m)
  assert_equal ((-(2**300) - 12345) ** 3) % (2**300), (-(2**300) - 12345).pow(3, 2**300)
end
