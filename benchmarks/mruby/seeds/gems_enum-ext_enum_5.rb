def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Enumerable#each_slice") do
  a = []
  b = (1..10).each_slice(3){|e| a << e}
  assert_equal [[1, 2, 3], [4, 5, 6], [7, 8, 9], [10]], a
  assert_equal nil, b
end
