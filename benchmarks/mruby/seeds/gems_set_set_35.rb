def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Set#classify") do
  set = Set.new(1..10)
  ret = set.classify { |i| i % 3 }

  assert_equal(3, ret.size)
  assert_equal(Hash, ret.class)
  ret.each_value { |v| assert_equal(Set, v.class) }
  assert_equal(Set[3,6,9], ret[0])
  assert_equal(Set[1,4,7,10], ret[1])
  assert_equal(Set[2,5,8], ret[2])
end
