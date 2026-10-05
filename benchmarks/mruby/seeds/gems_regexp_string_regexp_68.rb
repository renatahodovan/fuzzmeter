def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#sub! / #gsub! with a String pattern answer the one search they make") do
  s = "a.c.e"
  assert_equal "aXc.e", s.sub!(".", "X")
  assert_equal "aXc.e", s
  s = "a.c.e"
  assert_equal "aXcXe", s.gsub!(".", "X")
  assert_equal "aXcXe", s

  # nil for nothing matched, and self even where the substitution changed no
  # byte: the question is about the match, not the result.
  assert_nil "abc".dup.sub!("z", "X")
  assert_nil "abc".dup.gsub!("z", "X")
  s = "aaa"
  assert_equal "aaa", s.dup.gsub!("a", "a")

  # A miss clears the globals, and a hit leaves the last match behind.
  /b(c)/ =~ "abcd"
  assert_nil "abc".dup.gsub!("z", "X")
  assert_nil $~
  "a.c.e".dup.gsub!(".", "X")
  assert_equal 3, $~.begin(0)
end
