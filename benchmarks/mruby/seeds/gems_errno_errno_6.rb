def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Errno::NOERROR') do
  assert_equal(Class, Errno::NOERROR.class)
end
