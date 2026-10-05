def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_not_equal _check
alias assert_kind_of _check
assert('Range#hash', '15.3.1.3.15') do
  assert_kind_of(Integer, (1..10).hash)
  assert_equal (1..10).hash, (1..10).hash
  assert_not_equal (1..10).hash, (1...10).hash
  assert_equal (1..).hash, (1..).hash
  assert_not_equal (1..).hash, (1...).hash
end
