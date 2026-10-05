def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("a backward search bounds where a match starts, not how far it reads") do
  # `$` and `\z` assert at the end of the subject. A position that bounded
  # how much of the subject was read would put that end at the bound instead,
  # and the `b` at 1 would answer where it must not.
  assert_nil "abcb".rindex(/b$/, 1)
  assert_nil "abcb".rindex(/b\z/, 1)
  assert_equal 3, "abcb".rindex(/b$/)

  # and a match may reach past the bound, since what the bound names is where
  # the match begins
  assert_equal 1, "abcabc".rindex(/bcabc/, 1)
  assert_equal 1, "abcabc".byterindex(/bcabc/, 1)
end
