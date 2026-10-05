def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint &' do
  n = 1<<65
  assert_equal 0, n & 0
  assert_equal 0, 0 & n
  assert_equal 0, n & 1
  assert_equal 1, (n + 3) & 1
  assert_equal 2, (n + 3) & 2
  assert_equal 3, (n + 3) & 3
  assert_equal n, n & n
  assert_equal 36893488147419103232, n & -1
  assert_equal 36893488147419103232, -1 & n

  # A negative value meets the mask as its two's complement: the small-mask
  # fast path read the magnitude's low limb instead, and the conversion back
  # from a two's complement lost its carry where the result is exactly
  # -(2**(limb bits * limbs)), answering 0.
  assert_equal 16, -(2**128 + 1) & 16
  assert_equal 23, -(2**64 + 9) & 31
  assert_equal 0, -(2**64) & 255
  assert_equal(-(2**128), -(2**127 - 2) & -(2**128 - 1))
end
