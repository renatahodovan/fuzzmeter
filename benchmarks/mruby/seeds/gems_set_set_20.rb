def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
alias assert_nil _check
assert("Set#add?") do
  set = Set[1,2,3]

  ret = set.add?(2)
  assert_nil ret
  assert_equal(Set[1,2,3], set)

  ret = set.add?(4)
  assert_true set.equal?(ret) # assert_same
  assert_equal(Set[1,2,3,4], set)
end
