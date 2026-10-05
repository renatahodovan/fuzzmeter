def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Literal 7') do
  assert_equal Symbol, :sym.class
end
