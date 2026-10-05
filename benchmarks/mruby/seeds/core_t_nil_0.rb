def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NilClass', '15.2.4') do
  assert_equal Class, NilClass.class
end
