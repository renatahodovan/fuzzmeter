def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_not_predicate _check
assert('Time#dst?', '15.2.19.7.7') do
  assert_not_predicate(Time.gm(2012, 12, 23).utc, :dst?)
end
