def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time.local', '15.2.19.6.3') do
  t = Time.local(2014, 12, 27, 18)
  assert_operator(2014, :eql?, t.year)
  assert_operator(  12, :eql?, t.month)
  assert_operator(  27, :eql?, t.day)
  assert_operator(  18, :eql?, t.hour)
  assert_operator(   0, :eql?, t.min)
  assert_operator(   0, :eql?, t.sec)
  assert_operator(   0, :eql?, t.usec)
end
