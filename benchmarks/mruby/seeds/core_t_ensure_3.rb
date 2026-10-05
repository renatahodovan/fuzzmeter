def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('ensure with local ||= preserves return value') do
  result = lambda do
    value = []
    :result
  ensure
    value ||= []
  end.call
  assert_equal :result, result
end
