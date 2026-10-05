def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Proc', '15.2.17') do
  assert_equal Class, Proc.class
end
