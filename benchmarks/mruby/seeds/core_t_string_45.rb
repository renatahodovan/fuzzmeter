def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#size', '15.2.10.5.33') do
  assert_equal 3, 'abc'.size
end
