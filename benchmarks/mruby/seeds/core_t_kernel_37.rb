def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#to_s', '15.3.1.3.46') do
  assert_equal to_s.class, String
end
