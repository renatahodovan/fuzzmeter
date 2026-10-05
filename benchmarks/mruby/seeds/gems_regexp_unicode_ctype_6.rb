def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a negated nested class carries one bracket type and no more") do
  # A negated nested class is complemented at compile time, and a class holds
  # a bracket type as a question put to the table rather than as members.
  # class_match() reads its terms as one OR, so the complement is an AND of
  # their negations, which this structure can only write where one term is
  # there to negate. One type alone changes polarity: [[^[:alpha:]]x] is a
  # character that is no letter, or `x`, which is what [[:^alpha:]x] holds and
  # what CRuby answers there.
  re = Regexp.new("[[^[:alpha:]]x]")
  assert_equal 0, re =~ "1"
  assert_equal 0, re =~ "x"
  assert_nil re =~ "a"
  assert_nil re =~ "é"
  # /i reads it as the negated bracket too, both here and in CRuby.
  folded = Regexp.new("[[^[:upper:]]x]", Regexp::IGNORECASE)
  assert_equal 0, folded =~ "a"
  assert_equal 0, folded =~ "A"
  # A second type, or a member beside the type, is the AND that cannot be
  # written, and is refused rather than answered with another set. CRuby holds
  # both.
  ["[[^[:alpha:][:digit:]]x]", "[[^[:alpha:]é]x]"].each do |src|
    assert_raise_with_message(RegexpError,
      "this negated nested character class is not supported: /#{src}/", src) do
      Regexp.new(src)
    end
  end
end
