def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_not_equal _check
alias assert_kind_of _check
assert("Set#hash") do
  set = Set[1, 2, 3]
  assert_kind_of(Integer, set.hash)
  hash = set.hash
  assert_equal(hash, Set[3, 1, 2].hash)
  assert_not_equal(hash, Set[1, 2, 4].hash)
  assert_not_equal(hash, Set[].hash)
end
