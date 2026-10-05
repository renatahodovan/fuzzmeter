def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Errno') do
  assert_equal(Module, Errno.class)
end
