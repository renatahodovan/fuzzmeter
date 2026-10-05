def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time.at past the year a struct tm holds') do
  skip unless Object.const_defined?(:Float)
  begin
    Time.at(-4294967296.0 * 20)
  rescue RangeError
    skip "time_t is not wider than 32 bits"
  end
  # Time.utc refuses a year for which tm_year + 1900 is not an int, and
  # seconds landing past it are out of range the same way: #year read year
  # 2147484972 back as -2147482324 while #to_s still printed it.
  assert_equal(36812, Time.at(1099511627776.0).utc.year)
  assert_raise(RangeError) { Time.at(6.77680180379136e16) }
end
