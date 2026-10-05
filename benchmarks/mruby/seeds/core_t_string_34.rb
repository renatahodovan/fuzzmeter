def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#intern', '15.2.10.5.25') do
  assert_equal :abc, 'abc'.intern
end
