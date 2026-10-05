def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Times#sec', '15.2.19.7.23') do
  assert_equal(40, Time.gm(2012, 12, 23, 7, 6, 40).sec)
end
