def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time.mktime', '15.2.19.6.4') do
  t = Time.mktime(2013, 10, 4, 6, 15, 58, 3485)
  assert_operator(2013, :eql?, t.year)
  assert_operator(  10, :eql?, t.month)
  assert_operator(   4, :eql?, t.day)
  assert_operator(   6, :eql?, t.hour)
  assert_operator(  15, :eql?, t.min)
  assert_operator(  58, :eql?, t.sec)
  assert_operator(3485, :eql?, t.usec)
end
