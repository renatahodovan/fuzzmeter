def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#index and String#rindex with regexp set the match globals") do
  assert_equal 1, "abc".index(/(b)/)
  assert_equal "b", $1
  assert_equal "b", Regexp.last_match(0)

  # the match `rindex` stopped on, not one it walked past on the way there
  assert_equal 4, "abcabc".rindex(/(b)/)
  assert_equal 4, $~.begin(0)

  # a failed match clears $~, which is why both search through `match` rather
  # than `match?`
  "zzz" =~ /z/
  assert_nil "abc".index(/x/)
  assert_nil $~
  "zzz" =~ /z/
  assert_nil "abc".rindex(/x/)
  assert_nil $~

  # so does a position that lands outside the subject
  "zzz" =~ /z/
  assert_nil "abc".index(/b/, 10)
  assert_nil $~
  "zzz" =~ /z/
  assert_nil "abc".rindex(/b/, -10)
  assert_nil $~

  # and so does a match that starts past what the search asked for: `rindex`
  # walks past it and does not leave it behind
  "zzz" =~ /z/
  assert_nil "abc".rindex(/c/, 1)
  assert_nil $~
end
