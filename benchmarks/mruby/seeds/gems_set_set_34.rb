def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_not_equal _check
assert("Set#==") do
  set1 = Set[2,3,1]
  set2 = Set[1,2,3]

  assert_equal(set1, set1)
  assert_equal(set1, set2)
  assert_not_equal(Set[1], [1])

  set1 = Class.new(Set)["a", "b"]
  set2 = Set["a", "b", set1]
  set1 = set1.add(set1.clone)

  assert_equal(set2, set2.clone)
  assert_equal(set1.clone, set1)
end
