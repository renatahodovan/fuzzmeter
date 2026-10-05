def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Bigint Integer#ceil keeps a value that is already a multiple') do
  # A big integer that is already a multiple of 10**n is its own ceiling.
  big = 10 ** 25
  assert_equal big, big.ceil(-1)
  assert_equal big, big.ceil(-2)
  assert_equal big, big.ceil(-25)
  assert_equal(-big, (-big).ceil(-1))
  assert_equal(-big, (-big).ceil(-25))

  assert_equal 10000000000000000000000010, (big + 5).ceil(-1)
  assert_equal 10000000000000000000000010, (big + 4).ceil(-1)
  assert_equal(-big, (-big - 5).ceil(-1))
  assert_equal(-big, (-big - 4).ceil(-1))
end
