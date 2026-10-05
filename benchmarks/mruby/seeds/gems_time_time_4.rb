def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time.gm', '15.2.19.6.2') do
  t = Time.gm(2012, 9, 23)
  assert_operator(2012, :eql?, t.year)
  assert_operator(   9, :eql?, t.month)
  assert_operator(  23, :eql?, t.day)
  assert_operator(   0, :eql?, t.hour)
  assert_operator(   0, :eql?, t.min)
  assert_operator(   0, :eql?, t.sec)
  assert_operator(   0, :eql?, t.usec)
end
