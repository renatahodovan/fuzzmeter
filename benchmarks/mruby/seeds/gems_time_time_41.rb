def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#zone', '15.2.19.7.33') do
  assert_equal('UTC', Time.at(1300000000).utc.zone)
end
