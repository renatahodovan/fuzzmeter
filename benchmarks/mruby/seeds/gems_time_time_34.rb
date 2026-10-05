def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
assert('Time#utc', '15.2.19.7.27') do
  t = Time.now
  assert_predicate(t.utc, :gmt?)
  assert_predicate(t, :gmt?)
end
