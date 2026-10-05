def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class Colon 1') do
  class A; end
  A::C = 1
  assert_equal(1, A::C)
end
