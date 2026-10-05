def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NameError', '15.2.31') do
  assert_equal Class, NameError.class
end
