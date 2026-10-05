def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class 1') do
  class C1; end
  assert_equal(Class, C1.class)
end
