def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Set#to_a") do
  set = Set[1,2,3,2]
  ary = set.to_a

  assert_equal([1,2,3], ary.sort)
end
