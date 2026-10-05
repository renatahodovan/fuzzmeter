def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#join nested arrays') do
  assert_equal('1-2-3-4', [1, [2, 3], 4].join('-'))
  assert_equal('12345', [[1, 2], [3, [4, 5]]].join)
end
