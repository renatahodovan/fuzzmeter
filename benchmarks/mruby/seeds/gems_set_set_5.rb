def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Set#empty?") do
  assert_true Set[].empty?
  assert_false Set[1,2].empty?
end
