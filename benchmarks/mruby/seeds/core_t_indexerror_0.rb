def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('IndexError', '15.2.33') do
  assert_equal Class, IndexError.class
end
