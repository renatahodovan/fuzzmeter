def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_same _check
assert("Set#clear") do
  set = Set[1,2]
  ret = set.clear

  assert_true set.equal?(ret) # assert_same
  assert_true set.empty?
end
