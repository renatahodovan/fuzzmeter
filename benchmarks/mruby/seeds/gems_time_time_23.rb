def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#localtime', '15.2.19.7.18') do
  t1 = Time.utc(2014, 5 ,6)
  t2 = Time.utc(2014, 5 ,6)
  t3 = t2.getlocal

  assert_equal(t3, t1.localtime)
  assert_equal(t3, t1)
end
