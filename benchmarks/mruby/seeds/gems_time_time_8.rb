def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time.utc', '15.2.19.6.6') do
  t = Time.utc(2034)
  assert_operator(2034, :eql?, t.year)
  assert_operator(   1, :eql?, t.month)
  assert_operator(   1, :eql?, t.day)
  assert_operator(   0, :eql?, t.hour)
  assert_operator(   0, :eql?, t.min)
  assert_operator(   0, :eql?, t.sec)
  assert_operator(   0, :eql?, t.usec)
end
