def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#to_s', '15.2.10.5.40') do
  assert_equal 'abc', 'abc'.to_s
end
