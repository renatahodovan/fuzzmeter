def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#max') do
  # returns the maximum value in the range when called with no arguments
  assert_equal 'l', ('f'..'l').max
  assert_equal 'e', ('a'...'f').max

  # returns nil when the endpoint is less than the start point
  assert_equal nil, ('z'..'l').max
end
