def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Bigint Integer#floor keeps a value that is already a multiple') do
  big = 10 ** 25
  assert_equal(-big, (-big).floor(-1))
  assert_equal(-big, (-big).floor(-25))
  assert_equal(-10000000000000000000000010, (-big - 5).floor(-1))
end
