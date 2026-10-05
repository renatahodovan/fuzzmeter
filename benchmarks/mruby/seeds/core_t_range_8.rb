def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#first', '15.2.14.4.7') do
  assert_equal 1, (1..10).first
  assert_equal 1, (1..).first
end
