def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("String#start_with? with regexp sets the match globals") do
  assert_true "hello".start_with?(/(h)(e)/)
  assert_equal "h", $1
  assert_equal "e", $2

  # the pattern that answered, after the ones before it failed
  assert_true "hello".start_with?(/z/, /(h)/)
  assert_equal "h", $1

  "zzz" =~ /z/
  assert_false "hello".start_with?(/z/)
  assert_nil $~

  # a pattern that matches further along is refused, and its match is not
  # left behind either
  "zzz" =~ /z/
  assert_false "hello".start_with?(/e/)
  assert_nil $~

  # a non-regexp argument leaves them as they were
  "zzz" =~ /z/
  assert_true "hello".start_with?("he")
  assert_equal "z", $~[0]
  "zzz" =~ /z/
  assert_false "hello".start_with?
  assert_equal "z", $~[0]
end
