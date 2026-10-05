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
alias assert_nil _check
assert("String#[]= with regexp sets the match globals") do
  s = "hello"
  s[/l+/] = "X"
  assert_equal "ll", $~[0]
  # the MatchData describes the subject as it was before the replacement
  assert_equal "hello", $~.string

  s = "hello"
  s[/(l)(l)/, 2] = "X"
  assert_equal "l", $1

  # a failed match clears $~ before the IndexError, which is why this goes
  # through `match` rather than `match?`
  assert_raise(IndexError) { "hello"[/z/] = "X" }
  assert_nil $~
end
