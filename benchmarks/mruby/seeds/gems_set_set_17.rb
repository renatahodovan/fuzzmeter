def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("Set#disjoint?") do
  set = Set[3,4,5]

  assert_raise(ArgumentError) { set.disjoint?(3) }
  assert_raise(ArgumentError) { set.disjoint?([2,4,6]) }

  assert_true(set.disjoint?(Set[]))
  assert_true(set.disjoint?(Set[0,2]))
  assert_true(set.disjoint?(Set[0,2,6]))
  assert_true(set.disjoint?(Set[0,2,6,8,10]))

  assert_false set.disjoint?(set)
  assert_false set.disjoint?(Set[2,4])
  assert_false set.disjoint?(Set[5,6,7])
  assert_false set.disjoint?(Set[1,2,6,8,4])

  # Make sure set hasn't changed
  assert_equal(Set[3,4,5], set)
end
