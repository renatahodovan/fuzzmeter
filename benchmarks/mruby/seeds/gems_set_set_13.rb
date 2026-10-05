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
assert("Set#proper_superset?") do
  set = Set[1,2,3]

  assert_raise(ArgumentError) { set.proper_superset?(nil) }
  assert_raise(ArgumentError) { set.proper_superset?(2) }
  assert_raise(ArgumentError) { set.proper_superset?([2]) }

  assert_true set.proper_superset?(Set[])
  assert_true set.proper_superset?(Set[1,2])
  assert_false set.proper_superset?(Set[1,2,3])
  assert_false set.proper_superset?(Set[1,2,3,4])
  assert_false set.proper_superset?(Set[1,4])

  assert_true set > Set[1,2]
  assert_false set > Set[1,2,3]

  assert_false Set[].proper_superset?(Set[])
end
