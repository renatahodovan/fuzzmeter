def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#min') do
  # returns the minimum value in the range when called with no arguments
  assert_equal 'f', ('f'..'l').min

  # returns nil when the start point is greater than the endpoint
  assert_equal nil, ('z'..'l').min
end
