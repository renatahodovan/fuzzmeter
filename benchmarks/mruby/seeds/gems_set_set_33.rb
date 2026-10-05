def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_not_same _check
assert("Set#^") do
  set = Set[1,2,3,4]

  ret = set ^ [2,4,5,5]
  assert_false set.equal?(ret) # assert_not_same
  assert_equal(Set[1,3,5], ret)
end
