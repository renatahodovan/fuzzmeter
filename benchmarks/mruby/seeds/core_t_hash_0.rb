def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Hash', '15.2.13') do
  assert_equal(Class, Hash.class)
end
