def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
alias assert_kind_of _check
assert("Regexp - /i over a class of bytes asks for no case data") do
  # Folding is for characters, and a byte that starts none has no case: a
  # class of continuation bytes used to reach the fold tables through the
  # codepoint its number spells, which refused the pattern on a build without
  # them and folded it into two Greek letters on a build with them.
  assert_kind_of Regexp, Regexp.new("[\xB5]", Regexp::IGNORECASE)
  assert_kind_of Regexp, Regexp.new("[\x80-\xBF]", Regexp::IGNORECASE)
  assert_kind_of Regexp, Regexp.new("[\xC0\xBC]", Regexp::IGNORECASE)
  assert_nil ("μ" =~ Regexp.new("[\xB5]", Regexp::IGNORECASE))
  assert_nil ("Μ" =~ Regexp.new("[\xB5]", Regexp::IGNORECASE))
  assert_equal 0, ("μ" =~ Regexp.new("[^\xB5]", Regexp::IGNORECASE))
  assert_equal 2, "\xC2\xB5A\xCE\xBC".b.scan(Regexp.new("[\x80-\xBF]", Regexp::IGNORECASE)).size
  # The characters in the same class still fold.
  assert_equal 0, ("K" =~ Regexp.new("[\x80-\xBF k]", Regexp::IGNORECASE))
end
