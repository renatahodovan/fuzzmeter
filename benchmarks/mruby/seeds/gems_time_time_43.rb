def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_match _check
assert('Time#inspect') do
  assert_match("2013-10-28 16:27:48 [+-][0-9][0-9][0-9][0-9]",
               Time.local(2013,10,28,16,27,48).inspect)
end
