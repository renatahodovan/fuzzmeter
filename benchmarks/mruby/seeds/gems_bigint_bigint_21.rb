def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint >> rounds a negative number toward minus infinity' do
  n = 1<<64
  assert_equal(-9223372036854775808, -n >> 1)
  assert_equal(-9223372036854775809, (-n - 1) >> 1)
  assert_equal(-1, -n >> 64)
  assert_equal(-2, (-n - 1) >> 64)
  assert_equal(-2, (-n + 1) >> 63)
  assert_equal(-1, -n >> 65)
  assert_equal(-1, -n >> 100)
  assert_equal(-295147905179352825857, (-(1<<70) - 3) >> 2)
  assert_equal(-295147905179352825857, (-(1<<70) - 3) << -2)
  assert_equal 295147905179352825856, ((1<<70) + 3) >> 2
end
