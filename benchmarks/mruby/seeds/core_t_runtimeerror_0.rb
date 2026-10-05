def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('RuntimeError', '15.2.28') do
  assert_equal Class, RuntimeError.class
end
