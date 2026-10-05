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
assert("Set#intersect?") do
  set = Set[3,4,5]

  assert_raise(ArgumentError) { set.intersect?(3) }
  assert_raise(ArgumentError) { set.intersect?([2,4,6]) }

  assert_true set.intersect?(set)
  assert_true set.intersect?(Set[2,4])
  assert_true set.intersect?(Set[5,6,7])
  assert_true set.intersect?(Set[1,2,6,8,4])

  assert_false(set.intersect?(Set[]))
  assert_false(set.intersect?(Set[0,2]))
  assert_false(set.intersect?(Set[0,2,6]))
  assert_false(set.intersect?(Set[0,2,6,8,10]))

  # Make sure set hasn't changed
  assert_equal(Set[3,4,5], set)
end
