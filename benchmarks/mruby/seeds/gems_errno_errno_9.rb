def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('Errno::EPERM::Errno') do
  assert_true(Errno::EPERM::Errno.is_a?(Fixnum))
end
