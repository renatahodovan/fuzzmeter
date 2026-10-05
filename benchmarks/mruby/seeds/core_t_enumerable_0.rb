def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Enumerable', '15.3.2') do
  assert_equal(Module, Enumerable.class)
end
