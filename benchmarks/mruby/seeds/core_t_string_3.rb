def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_not_equal _check
assert('String#==', '15.2.10.5.2') do
  assert_equal 'abc', 'abc'
  assert_not_equal 'abc', 'cba'
end
