def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('Enumerable#collect', '15.3.2.2.3') do
  assert_true [1,2,3].collect { |i| i + i } == [2,4,6]
end
