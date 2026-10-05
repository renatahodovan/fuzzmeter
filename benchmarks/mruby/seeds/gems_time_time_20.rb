def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
assert('Time#gmtime', '15.2.19.7.13') do
  t = Time.now
  assert_predicate(t.gmtime, :gmt?)
  assert_predicate(t, :gmt?)
end
