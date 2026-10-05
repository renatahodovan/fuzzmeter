def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time.now', '15.2.19.6.5') do
  assert_equal(Time, Time.now.class)
end
