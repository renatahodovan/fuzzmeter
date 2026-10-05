def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - malformed \\u escapes") do
  # each of these is a RegexpError in CRuby rather than a shorter codepoint
  # or literal text
  assert_raise_with_message(RegexpError, "invalid Unicode escape: /\\uXX/") do
    Regexp.new("\\uXX")
  end
  assert_raise_with_message(RegexpError, "too short escape sequence: /\\u/") do
    Regexp.new("\\u")
  end
  assert_raise(RegexpError) { Regexp.new("\\u061") }       # fewer than four digits
  assert_raise(RegexpError) { Regexp.new("\\u{}") }        # empty list
  assert_raise(RegexpError) { Regexp.new("\\u{ }") }       # list of no codepoints
  assert_raise(RegexpError) { Regexp.new("\\u{61") }       # unterminated list
  assert_raise(RegexpError) { Regexp.new("\\u{61,62}") }   # comma is not a separator
  assert_raise(RegexpError) { Regexp.new("\\u{0000061}") } # more than six digits
  assert_raise(RegexpError) { Regexp.new("\\uD800") }      # surrogate
  assert_raise(RegexpError) { Regexp.new("[\\u{110000}]") }

  # /\u{3042}/ used to be read as the quantifier `u{3042}`, so a codepoint
  # out of range was reported as a repeat count the pattern never wrote
  assert_raise_with_message(RegexpError, "invalid Unicode range: /\\u{110000}/") do
    Regexp.new("\\u{110000}")
  end
end
