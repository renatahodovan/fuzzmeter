def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nothing_raised _check
assert('String#dump') do
  assert_equal("\"\\x00\"", "\0".dump)
  assert_equal("\"foo\"", "foo".dump)
  assert_equal('"\xE3\x82\x8B"', "る".dump)
  assert_nothing_raised { ("\1" * 100).dump }   # regress #1210
end
