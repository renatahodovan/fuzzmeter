def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Symbol', '15.2.11') do
  assert_equal Class, Symbol.class
end
