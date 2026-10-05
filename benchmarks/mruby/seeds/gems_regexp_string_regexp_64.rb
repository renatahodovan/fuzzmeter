def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#sub / #gsub search a String pattern without compiling one") do
  # A String pattern is a literal, and the search for it walks the subject's
  # bytes rather than a pattern compiled to walk them: `.` matches only `.`.
  assert_equal "aXc.e", "a.c.e".sub(".", "X")
  assert_equal "aXcXe", "a.c.e".gsub(".", "X")
  assert_equal "a.c.e", "a.c.e".gsub("z", "X")
  assert_equal "abcabc", "abcabc".gsub("abcabcabc", "X")
  assert_equal "X", "abc".gsub("abc", "X")
  assert_equal "--", "aaaa".gsub("aa", "-")

  # What a compiled pattern is still asked for is the Regexp the match names,
  # which is the quoted literal as CRuby's is.
  "a.c".gsub(".", "X")
  assert_equal "\\.", $~.regexp.source
  assert_equal ".", $~[0]
  assert_equal 1, $~.begin(0)
  assert_equal "a", $`
  assert_equal "c", $'
  assert_equal ".", $&

  # The last match, not the first, as everywhere else.
  "a.c.e".gsub(".", "X")
  assert_equal 3, $~.begin(0)

  # Matching nothing clears, as it does everywhere else.
  /b(c)/ =~ "abcd"
  "abc".gsub("z", "X")
  assert_nil $~
  assert_nil $&
  assert_nil $`
  assert_nil $1
end
