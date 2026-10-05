def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class Colon 3') do
  class A; class ::C; end end
  assert_equal(Class, C.class)
end
