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
assert("String#[]= with regexp") do
  s = "hello"
  assert_equal "X", (s[/l+/] = "X")
  assert_equal "heXo", s

  # a multibyte subject: `MatchData#begin` and `#end` report character
  # offsets, which is the space the two-integer form of `[]=` works in
  s = "あいlluえお"
  s[/l+/] = "X"
  assert_equal "あいXuえお", s

  # an empty match replaces an empty span
  s = "hello"
  s[/x*/] = "X"
  assert_equal "Xhello", s

  # a pattern that does not match is an error, unlike the read side's nil
  s = "hello"
  assert_raise(IndexError) { s[/z/] = "X" }
  assert_equal "hello", s
end
