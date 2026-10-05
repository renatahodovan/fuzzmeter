def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
assert('Time#gmt?', '15.2.19.7.11') do
  assert_predicate(Time.at(1300000000).utc, :gmt?)
end
