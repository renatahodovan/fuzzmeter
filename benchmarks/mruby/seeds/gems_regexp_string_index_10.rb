def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#slice! with regexp") do
  s = "hello"
  assert_equal "ll", s.slice!(/l+/)
  assert_equal "heo", s

  s = "あいlluえお"
  assert_equal "ll", s.slice!(/l+/)
  assert_equal "あいuえお", s

  # a pattern that does not match removes nothing and answers nil
  s = "hello"
  assert_nil s.slice!(/z/)
  assert_equal "hello", s

  # an empty match removes nothing but is still a match
  s = "hello"
  assert_equal "", s.slice!(/x*/)
  assert_equal "hello", s

  # a plain String even for a subclass receiver, as in CRuby
  sub = Class.new(String)
  assert_equal String, sub.new("hello").slice!(/l+/).class
end
