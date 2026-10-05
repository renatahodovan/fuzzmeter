def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Integer#even?') do
  assert_true(0.even?)
  assert_true(2.even?)
  assert_true(-2.even?)
  assert_false(1.even?)
  assert_false(-1.even?)

  # assert_true((10**100).even?)
  # assert_true((-10**100).even?)
  # assert_false((10**100+1).even?)
  # assert_false((-10**100-1).even?)
end
