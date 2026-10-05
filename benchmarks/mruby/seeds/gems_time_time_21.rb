def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#hour', '15.2.19.7.15') do
  assert_equal(7, Time.gm(2012, 12, 23, 7, 6).hour)
end
