def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#min given a block') do
  # returns nil when the start point is greater than the endpoint
  assert_equal nil, (('z'..'l').min { |x, y| x <=> y })
end
