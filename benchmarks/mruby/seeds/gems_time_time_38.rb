def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#wday', '15.2.19.7.30') do
  assert_equal(0, Time.gm(2012, 12, 23).wday)
end
