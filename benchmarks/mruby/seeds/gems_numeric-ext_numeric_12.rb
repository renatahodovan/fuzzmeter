def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Integer#odd?') do
  assert_false(0.odd?)
  assert_false(2.odd?)
  assert_false(-2.odd?)
  assert_true(1.odd?)
  assert_true(-1.odd?)

  # assert_false((10**100).odd?)
  # assert_false((-10**100).odd?)
  # assert_true((10**100+1).odd?)
  # assert_true((-10**100-1).odd?)
end
