def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class', '15.2.3') do
  assert_equal(Class, Class.class)
end
