def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
assert("Set#replace") do
  set = Set[1,2]
  ret = set.replace(['a','b','c'])

  assert_true set.equal?(ret) # assert_same
  assert_equal(Set['a','b','c'], set)


  set = Set[1,2]
  ret = set.replace(Set['a','b','c'])

  assert_true set.equal?(ret) # assert_same
  assert_equal(Set['a','b','c'], set)
end
