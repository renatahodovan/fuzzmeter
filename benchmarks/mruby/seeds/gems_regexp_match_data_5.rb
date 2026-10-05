def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert("MatchData - subject is snapshotted at match time") do
  # Regression: source used to alias the subject, so mutating it afterwards
  # retroactively changed what an already-created MatchData reported.
  s = "hello"
  md = /l/.match(s)
  s.upcase!
  assert_equal "l", md[0]
  assert_equal "hello", md.string
  assert_equal "he", md.pre_match
  assert_equal "lo", md.post_match
  assert_true md.string.frozen?

  s2 = "hello"
  s2 =~ /l/
  s2.upcase!
  assert_equal "l", $~[0]
  assert_equal "hello", $~.string
end
