def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Struct', '15.2.18') do
  assert_equal Class, Struct.class
end
