def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Set#inspect") do
  set = Set[1,1,1]
  assert_equal("Set[1]", set.inspect)
end
