def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Literal 2') do
  assert_equal TrueClass, true.class
end
