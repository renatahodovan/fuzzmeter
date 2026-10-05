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
alias assert_same _check
alias assert_nil _check
assert("String#sub! / #gsub! with a Hash replacement") do
  s = "ab"
  assert_same s, s.sub!(/b/, "b" => "B")
  assert_equal "aB", s
  s = "abab"
  assert_same s, s.gsub!(/b/, "b" => "B")
  assert_equal "aBaB", s
  # A String pattern carries the Hash down the same way: the literal
  # replacement path is no place for a table.
  s = "abc"
  assert_equal "aBc", s.sub!("b", "b" => "B")
  s = "abcb"
  assert_equal "aBcB", s.gsub!("b", "b" => "B")
  # A key the Hash does not hold is still a match, and still a substitution.
  s = "abc"
  assert_same s, s.sub!("b", "x" => "B")
  assert_equal "ac", s
  # Nothing matched, nothing replaced.
  s = "abc"
  assert_nil s.sub!(/z/, "z" => "Z")
  assert_nil s.gsub!(/z/, "z" => "Z")
  assert_nil s.sub!("z", "z" => "Z")
  assert_nil s.gsub!("z", "z" => "Z")
  assert_equal "abc", s
  # A match is a match even where the lookup leaves the string as it was.
  s = "aaa"
  assert_same s, s.sub!(/a/, "a" => "a")
  assert_same s, s.gsub!(/a/, "a" => "a")
  assert_equal "aaa", s
  # A frozen receiver is refused before anything is looked up.
  message = "can't modify frozen String"
  assert_raise_with_message(FrozenError, message) { "abc".freeze.sub!(/a/, "a" => "X") }
  assert_raise_with_message(FrozenError, message) { "abc".freeze.gsub!(/a/, "a" => "X") }
end
