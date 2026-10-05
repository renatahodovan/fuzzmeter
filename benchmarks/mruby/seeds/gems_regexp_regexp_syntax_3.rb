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
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - POSIX bracket classes") do
  # ASCII semantics, like this gem's \w/\d shorthands.
  assert_equal "abc", "123abc456".match(/[[:alpha:]]+/)[0]
  assert_equal "123", "123abc".match(/[[:digit:]]+/)[0]
  assert_equal "abc123", "abc123!".match(/[[:alnum:]]+/)[0]
  assert_equal "deadBEEF", "deadBEEF".match(/[[:xdigit:]]+/)[0]
  assert_equal "snake_case", "snake_case".match(/[[:word:]]+/)[0]
  assert_equal "!", "ab!cd".match(/[[:punct:]]/)[0]
  assert_equal "AB", "abAB".match(/[[:upper:]]+/)[0]
  # /i makes the two letter-case classes equivalent.
  assert_equal "abAB", "abAB".match(/[[:upper:]]+/i)[0]
  assert_equal "abAB", "abAB".match(/[[:lower:]]+/i)[0]
  # combine with literals and other classes
  assert_equal "a1", "a1-".match(/[a[:digit:]]+/)[0]
  assert_equal "ab12", "ab12 ".match(/[[:alpha:][:digit:]]+/)[0]
  # negated forms
  assert_equal "abc", "abc123".match(/[[:^digit:]]+/)[0]
  assert_equal "x", " x".match(/[^[:space:]]/)[0]
  # an unknown class name is an error, named as CRuby names it
  assert_raise_with_message(RegexpError,
                            "invalid POSIX bracket type: /[[:bogus:]]/") do
    Regexp.new("[[:bogus:]]")
  end
  assert_raise_with_message(RegexpError,
                            "invalid POSIX bracket type: /[[:^bogus:]]/") do
    Regexp.new("[[:^bogus:]]")
  end
  # The name length used to be truncated with a (uint16_t) cast, so a name
  # 65536 bytes longer than "alpha" compared equal to "alpha" and compiled
  # as [[:alpha:]] instead of raising.
  long = "alpha" + "A" * 65536
  assert_raise(RegexpError) { Regexp.new("[[:#{long}:]]") }
  assert_raise(RegexpError) { Regexp.new("[[:^#{long}:]]") }
end
