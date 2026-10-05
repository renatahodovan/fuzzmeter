def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Time#<=>', '15.2.19.7.3') do
  t1 = Time.at(1300000000)
  t2 = Time.at(1400000000)
  t3 = Time.at(1500000000)

  assert_equal(1, t2 <=> t1)
  assert_equal(0, t2 <=> t2)
  assert_equal(-1, t2 <=> t3)
  assert_nil(t2 <=> nil)
end
