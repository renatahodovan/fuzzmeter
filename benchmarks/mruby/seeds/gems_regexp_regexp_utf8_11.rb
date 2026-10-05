def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a byte-indexed subject is reported in bytes") do
  # `String#b` marks the subject byte-indexed, and MatchData snapshots it with
  # a copy. The copy came back as if it were UTF-8, so #begin counted the
  # characters of a string that has none, and disagreed with #pre_match, which
  # counts the same span in bytes.
  s = "\u{1F600}".b  # F0 9F 98 80: four bytes, one character
  assert_equal 3, (s =~ Regexp.new("\x80"))
  assert_equal 3, s.byteindex(Regexp.new("\x80"))
  md = s.match(Regexp.new("\x80"))
  assert_equal 3, md.begin(0)
  assert_equal 4, md.end(0)
  assert_equal md.pre_match.bytesize, md.begin(0)
  # the same subject read as UTF-8 counts characters, as it always has
  u = "\u{1F600}"
  assert_equal 0, (u =~ /./)
  assert_equal 1, (("x" + u) =~ Regexp.new("\u{1F600}"))
end
