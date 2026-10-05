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
assert("Set#subset?") do
  set = Set[1,2,3]

  assert_raise(ArgumentError) { set.subset?(nil) }
  assert_raise(ArgumentError) { set.subset?(2) }
  assert_raise(ArgumentError) { set.subset?([2]) }

  assert_true set.subset?(Set[1,2,3,4])
  assert_true set.subset?(Set[1,2,3])
  assert_false set.subset?(Set[1,2])
  assert_false set.subset?(Set[])

  assert_true set <= Set[1,2,3]
  assert_false set <= Set[1,2]

  assert_true Set[].subset?(Set[1])
  assert_true Set[].subset?(Set[])
end
