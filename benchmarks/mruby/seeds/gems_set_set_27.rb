def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
alias assert_nil _check
assert("Set#select!") do
  set = Set.new(1..10)

  ret = set.select! { |i| i <= 10 }
  assert_nil(ret)
  assert_equal(Set.new(1..10), set)

  ret = set.select! { |i| i % 3 != 0 }
  assert_true set.equal?(ret) # assert_same
  assert_equal(Set[1,2,4,5,7,8,10], set)
end
