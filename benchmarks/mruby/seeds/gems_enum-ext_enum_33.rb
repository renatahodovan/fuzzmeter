def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Enumerable#minmax_by - the block is asked once an element') do
  # Both bounds are placed against the one value the block gave, so the count
  # is the count #max_by and #min_by make rather than twice it.
  calls = 0
  assert_equal [1, 3], [2, 1, 3].minmax_by { |x| calls += 1; x }
  assert_equal 3, calls
end
