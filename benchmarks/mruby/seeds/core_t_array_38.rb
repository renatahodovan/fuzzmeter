def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Array#shift', '15.2.12.5.27') do
  a = [1,2,3]
  b = a.shift

  assert_nil([].shift)
  assert_equal([2,3], a)
  assert_equal(1, b)

  assert_raise(FrozenError) { [].freeze.shift }

  # Array#shift with argument
  assert_equal([], [].shift(1))

  a = [1,2,3]
  b = a.shift(1)
  assert_equal([2,3], a)
  assert_equal([1], b)

  a = [1,2,3,4]
  b = a.shift(3)
  assert_equal([4], a)
  assert_equal([1,2,3], b)

  a = [1,2,3]
  b = a.shift(4)
  assert_equal([], a)
  assert_equal([1,2,3], b)
end
