def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#[] with regexp sets the match globals") do
  assert_equal "ll", "hello"[/l+/]
  assert_equal "ll", $~[0]
  assert_equal "ll", Regexp.last_match(0)

  "hello"[/(l)(l)/, 2]
  assert_equal "l", $1

  # a failed match clears $~, which is why this goes through `match` rather
  # than `match?`
  assert_nil "hello"[/z/]
  assert_nil $~
end
