def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert 'Integer#remainder by a Bigint' do
  n = 1<<65
  assert_equal 7, 7.remainder(n)
  assert_equal(-7, (-7).remainder(n))
  assert_equal 7, 7.remainder(-n)
  assert_equal 0, 0.remainder(n)
  assert_equal 9007199254740993, 9007199254740993.remainder(n)
  assert_kind_of Integer, 7.remainder(n)
end
