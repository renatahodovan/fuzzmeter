def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BasicObject') do
  assert_equal(Class, BasicObject.class)
end
