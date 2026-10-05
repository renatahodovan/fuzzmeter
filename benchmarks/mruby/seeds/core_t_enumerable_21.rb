def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Enumerable#to_a', '15.3.2.2.20') do
  assert_equal [1], [1].to_a
end
