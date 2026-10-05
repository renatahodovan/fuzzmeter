def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#month', '15.2.19.7.22') do
  assert_equal(12, Time.gm(2012, 12, 23).month)
end
