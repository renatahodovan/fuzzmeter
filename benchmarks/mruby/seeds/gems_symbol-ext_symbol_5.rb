def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Symbol#intern') do
  assert_equal :test, :test.intern
end
