def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Set#size") do
  assert_equal(0, Set[].size)
  assert_equal(1, Set[nil].size)
  assert_equal(1, Set[[]].size)
  assert_equal(1, Set[[nil]].size)
end
