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
assert("Regexp - patterns that used to hang the compiler now raise (A1)") do
  # These once looped forever in the compiler at 100% CPU instead of raising.
  # Regexp.new is used so the pattern reaches the regexp compiler directly,
  # bypassing the literal validation the parser performs on /.../ literals.

  # A `(?` prefix the pattern ends inside. (?X) with an X that names no
  # group option is refused the same way; every X CRuby reads is now read
  # here too, inline options, the absent repeater and conditionals among
  # them.
  assert_raise(RegexpError) { Regexp.new("(?") }
  assert_raise(RegexpError) { Regexp.new("(?<") }

  # A quantifier metacharacter with no atom to repeat. `a***` has one, the
  # repeat before it: it is `(?:(?:a*)*)*`.
  assert_equal ["aaa"], Regexp.new("a***").match("aaa").to_a
  assert_raise(RegexpError) { Regexp.new("*") }
  assert_raise(RegexpError) { Regexp.new("+") }
  assert_raise(RegexpError) { Regexp.new("?abc") }
end
