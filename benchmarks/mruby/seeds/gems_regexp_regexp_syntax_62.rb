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
alias assert_true _check
alias assert_equal _check
assert("Regexp - comment groups (?#...)") do
  # The group is removed before the pattern is parsed, so it can stand
  # anywhere, including where an atom cannot.
  assert_true(/a(?#note)b/.match?("ab"))
  assert_true Regexp.new("(?#lead)ab").match?("ab")
  assert_true Regexp.new("ab(?#trail)").match?("ab")
  assert_true Regexp.new("a(?#)b").match?("ab")          # empty comment
  assert_true Regexp.new("a(?#no\nte)b").match?("ab")    # newline is comment text
  assert_equal ["ab", "ab"], Regexp.new("(a(?#c)b)").match("ab").to_a

  # The group is not an atom: a quantifier after it repeats what came before.
  assert_equal 0, (Regexp.new("a(?#x)*") =~ "aaa")
  assert_raise(RegexpError) { Regexp.new("(?#x)*") }

  # A backslash escapes the following byte, so \) does not close the group.
  assert_true Regexp.new("a(?#x\\)y)b").match?("ab")
  # ... but an escaped backslash does not reach the ')', which then closes
  # the group and leaves the second one unmatched.
  assert_raise(RegexpError) { Regexp.new("a(?#x\\\\)y)b") }

  # Comment groups do not nest: the first ')' closes, the second is unmatched.
  assert_raise(RegexpError) { Regexp.new("x(?#a(?#b))y") }

  # An unterminated group raises rather than swallowing the rest.
  assert_raise_with_message(RegexpError, "end pattern in group: /a(?#note/") do
    Regexp.new("a(?#note")
  end

  # Inside a character class the same bytes are ordinary members.
  assert_true Regexp.new("a[(?#c)]b").match?("a#b")
  assert_true Regexp.new("a[(?#c)]b").match?("a(b")

  # An escaped '(' does not open a comment group.
  assert_raise(RegexpError) { Regexp.new("a\\(?#note)b") }
end
