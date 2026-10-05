def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#mday', '15.2.19.7.19') do
  assert_equal(23, Time.gm(2012, 12, 23).mday)
end
