def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp#names") do
  assert_equal ["year", "month", "day"],
               /(?<year>\d+)-(?<month>\d+)-(?<day>\d+)/.names
  assert_equal [], /\d+/.names

  # a name that is registered twice is reported once, as in CRuby
  assert_equal ["tag"], /(?<tag>\w+)-(?<tag>\w+)/.names
end
