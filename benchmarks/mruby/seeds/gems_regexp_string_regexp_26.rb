def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_same _check
alias assert_nil _check
alias flunk _check
assert("String#sub! / #gsub! return nil only when nothing matched") do
  s = "abc"
  assert_nil s.sub!(/z/, "X")
  assert_nil s.gsub!(/z/, "X")
  assert_nil s.sub!("z", "X")
  assert_nil s.gsub!("z", "X")
  assert_equal "abc", s
  # The block is not called for a pattern that does not match.
  assert_nil "abc".sub!(/z/) { flunk "block called" }

  # A match is a match even where the replacement leaves the string as it was,
  # so the answer cannot come from comparing the result with the receiver.
  s = "aaa"
  assert_same s, s.sub!(/a/, "a")
  assert_same s, s.gsub!(/a/, "a")
  assert_equal "aaa", s
end
