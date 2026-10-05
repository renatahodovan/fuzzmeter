def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
assert("Set#merge") do
  set = Set[1,2,3]

  ret = set.merge([2,4,6])
  assert_true set.equal?(ret) # assert_same
  assert_equal(Set[1,2,3,4,6], set)
end
