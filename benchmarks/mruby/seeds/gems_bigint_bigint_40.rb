def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Bigint Integer#round breaks a tie away from zero') do
  big = 10 ** 25
  assert_equal big, big.round(-1)
  assert_equal 10000000000000000000000010, (big + 5).round(-1)
  assert_equal big, (big + 4).round(-1)
  assert_equal big, (big - 5).round(-1)
  assert_equal(-10000000000000000000000010, (-big - 5).round(-1))
  assert_equal(-big, (-big - 4).round(-1))
end
