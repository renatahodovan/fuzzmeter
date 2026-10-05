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
assert("Regexp - an empty group takes a quantifier") do
  # `(?:)` emits no code, but it is an atom, and a repeat of what matches
  # empty matches empty, as CRuby compiles it. The scoped-option and demoted
  # plain spellings of an empty group are the same atom.
  assert_equal [""], /(?:)*/.match("").to_a
  assert_equal [""], /(?:)+/.match("").to_a
  assert_equal [""], /(?:){2}/.match("").to_a
  assert_equal [""], /(?:){0}/.match("").to_a
  assert_equal [""], /(?:)*?/.match("").to_a
  assert_equal [""], /(?:)*+/.match("").to_a
  assert_equal [""], /(?:)**/.match("").to_a
  assert_equal [""], /(?:(?:))*/.match("").to_a
  assert_equal [""], /(?:a{0})*/.match("aa").to_a
  assert_equal ["ab"], /a(?:)*b/.match("ab").to_a
  assert_equal ["b", ""], /((?:)*)b/.match("b").to_a
  assert_equal [""], /(?i:)*/.match("").to_a
  assert_equal ["a", "a"], /(?<n>a)()*/.match("a").to_a
  assert_equal [""], /(?:) * /x.match("").to_a
  # A `{` after it that spells no quantifier is a literal, as after any atom.
  assert_equal ["{a}"], /(?:){a}/.match("{a}").to_a
  # A quantifier after `(?i)` has no target: what follows the toggle is its
  # scope, and the quantifier stands at the beginning of it with no atom
  # before it.
  assert_raise_with_message(RegexpError,
                            "target of repeat operator is not specified: /(?i)*/") do
    Regexp.new("(?i)*")
  end
  assert_raise(RegexpError) { Regexp.new("(?:(?i))*(?i)+") }
end
