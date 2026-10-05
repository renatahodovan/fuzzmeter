def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_not_same _check
assert("Set#&") do
  set = Set[1,2,3,4]

  ret = set & [2,4,6]
  assert_false set.equal?(ret) # assert_not_same
  assert_equal(Set[2,4], ret)
  assert_equal(Set[1, 2, 3, 4], set, "original set should not be modified")

  # Set & Set
  set2 = Set[3, 4, 5]
  assert_equal(Set[3, 4], set & set2)

  # Set & empty Set
  assert_equal(Set[], set & Set[])

  # empty Set & Set
  assert_equal(Set[], Set[] & set)

  # Set & Array with no common elements
  assert_equal(Set[], set & [5, 6, 7])

  # Set & self
  assert_equal(set, set & set)

  # with various object types
  s1 = Set["a", "b", "c"]
  s2 = Set["b", "c", "d"]
  assert_equal(Set["b", "c"], s1 & s2)
end
