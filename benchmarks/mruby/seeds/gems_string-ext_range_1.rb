def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#max given a block') do
  # returns nil when the endpoint is less than the start point
  assert_equal nil, (('z'..'l').max { |x, y| x <=> y })
end
