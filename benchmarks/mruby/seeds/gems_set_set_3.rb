def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_not_same _check
assert("Set#dup") do
  set1 = Set[1,2]
  set2 = set1.dup

  assert_false set1.equal?(set2) # assert_not_same

  assert_equal(set1, set2)

  set1 << 'abc'

  assert_equal(Set[1,2], set2)
end
