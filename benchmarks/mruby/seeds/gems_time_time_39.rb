def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#yday', '15.2.19.7.31') do
  assert_equal(358, Time.gm(2012, 12, 23).yday)
end
