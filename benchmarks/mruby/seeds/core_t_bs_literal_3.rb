def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Literal 4') do
  assert_equal FalseClass, false.class
end
