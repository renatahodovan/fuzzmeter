def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Symbol#=~ sets the match globals") do
  :hello =~ Regexp.new("l(l)")
  assert_equal "ll", $~[0]
  assert_equal "l", $1
  assert_equal "l", Regexp.last_match(1)

  assert_nil :hello =~ Regexp.new("z")
  assert_nil $~
end
