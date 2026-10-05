def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - \\u escapes") do
  # `\u` used to be unknown to the engine, which dropped the backslash and
  # left the rest as literal text: /\u00b5/ matched "u00b5" rather than "µ".
  assert_equal 0, (/\u00b5/ =~ "\xc2\xb5")
  assert_nil (/\u00b5/ =~ "u00b5")
  assert_equal 0, (/\u{b5}/ =~ "\xc2\xb5")
  assert_nil (/\u{b5}/ =~ "u{b5}")
  assert_equal 0, (/\u0061/ =~ "a")
  assert_equal 0, (/\u{3042}/ =~ "\xe3\x81\x82")
  assert_equal 0, (/\u{10FFFF}/ =~ "\xf4\x8f\xbf\xbf")

  # a codepoint is one atom, so a quantifier repeats the whole character
  # rather than its last UTF-8 byte
  assert_equal ["\xe3\x81\x82\xe3\x81\x82"], "\xe3\x81\x82\xe3\x81\x82".scan(/\u{3042}+/)
  assert_equal 0, (/\u{3042}{2}/ =~ "\xe3\x81\x82\xe3\x81\x82")

  # the list form is a sequence of atoms, so a following quantifier binds
  # to the last codepoint alone: /\u{61 62}+/ is `ab+`
  assert_equal "ab", "abbb"[/\u{61 62}/]
  assert_equal "abbb", "abbb"[/\u{61 62}+/]
  assert_nil ("b" =~ /\u{61 62}/)

  # under /x whitespace is skipped between tokens, and a list is one token,
  # so the spaces that separate its codepoints stay
  assert_equal 0, (Regexp.new("\\u{61 62}", Regexp::EXTENDED) =~ "ab")

  # /i folds an ASCII letter reached through `\u`, like a literal one
  assert_equal 0, (/\u0061/i =~ "A")
end
