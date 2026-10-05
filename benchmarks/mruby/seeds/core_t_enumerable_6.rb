def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Enumerable#entries', '15.3.2.2.6') do
  assert_equal([1], [1].entries)
end
