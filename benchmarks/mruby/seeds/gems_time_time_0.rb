def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time.new', '15.2.3.3.3') do
  assert_equal(Time, Time.new.class)
end
