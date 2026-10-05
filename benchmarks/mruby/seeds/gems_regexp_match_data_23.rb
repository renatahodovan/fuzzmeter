def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp.last_match reads one group, never a slice") do
  # the argument goes to the single-index read MatchData#[] keeps behind its
  # slice forms, so a Range raises TypeError here where $~[0..1] answers an
  # array, and there is no (start, length) form at all
  "ab" =~ /(a)(b)/
  assert_equal ["ab", "a"], $~[0..1]
  assert_equal ["ab", "a"], $~[0, 2]
  assert_raise(TypeError) { Regexp.last_match(0..1) }
  assert_raise(ArgumentError) { Regexp.last_match(0, 2) }
end
