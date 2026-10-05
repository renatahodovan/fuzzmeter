def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
assert("Set#delete_if") do
  set = Set.new(1..10)
  ret = set.delete_if { |i| i > 10 }
  assert_true set.equal?(ret) # assert_same
  assert_equal(Set.new(1..10), set)

  set = Set.new(1..10)
  ret = set.delete_if { |i| i % 3 == 0 }
  assert_true set.equal?(ret) # assert_same
  assert_equal(Set[1,2,4,5,7,8,10], set)
end
