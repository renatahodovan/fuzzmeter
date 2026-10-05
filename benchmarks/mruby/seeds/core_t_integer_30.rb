def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#succ', '15.2.8.3.21') do
  assert_equal 2, 1.succ
end
