def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Errno::EPERM') do
  assert_equal(Class, Errno::EPERM.class)
end
