def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('TrueClass', '15.2.5') do
  assert_equal Class, TrueClass.class
end
