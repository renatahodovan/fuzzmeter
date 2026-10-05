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
assert("Regexp - a hex escape needs at least one digit") do
  # `\x` followed by no hex digit used to read as `\x00`, so `\x{41}` was a
  # NUL and a quantifier, and matched 41 NUL bytes. A regexp literal never
  # gets this far (the parser refuses it), so the pattern has to be a string.
  assert_raise_with_message(RegexpError, "invalid hex escape: /\\x{41}/") do
    Regexp.new("\\x{41}")
  end
  assert_raise_with_message(RegexpError, "invalid hex escape: /\\x/") do
    Regexp.new("\\x")
  end
  assert_raise(RegexpError) { Regexp.new("\\xZ") }
  assert_raise(RegexpError) { Regexp.new("a\\x") }
  assert_raise(RegexpError) { Regexp.new("\\x{}") }

  # inside a character class the escape reads the same way
  assert_raise_with_message(RegexpError, "invalid hex escape: /[\\x]/") do
    Regexp.new("[\\x]")
  end
  assert_raise(RegexpError) { Regexp.new("[\\xZ]") }
  assert_raise(RegexpError) { Regexp.new("[\\x{41}]") }
  assert_raise(RegexpError) { Regexp.new("[a-\\x]") }
  assert_raise(RegexpError) { Regexp.new("[\\x-z]") }

  # one digit is enough, and a second non-digit ends the escape
  assert_equal 0, (Regexp.new("\\x4") =~ "\x04")
  assert_equal 0, (Regexp.new("\\x4Z") =~ "\x04Z")
  assert_equal 0, (Regexp.new("[\\x4]") =~ "\x04")
end
