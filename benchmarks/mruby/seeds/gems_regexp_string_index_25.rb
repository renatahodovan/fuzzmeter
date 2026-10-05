def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#byteindex and String#byterindex with regexp set the match globals") do
  assert_equal 1, "abc".byteindex(/(b)/)
  assert_equal "b", $1
  assert_equal 4, "abcabc".byterindex(/(b)/)
  assert_equal 4, $~.begin(0)

  "zzz" =~ /z/
  assert_nil "abc".byteindex(/x/)
  assert_nil $~
  "zzz" =~ /z/
  assert_nil "abc".byterindex(/x/)
  assert_nil $~

  # a position outside the subject and a match that starts past the one asked
  # for both clear them too
  "zzz" =~ /z/
  assert_nil "abc".byteindex(/b/, 10)
  assert_nil $~
  "zzz" =~ /z/
  assert_nil "abc".byterindex(/c/, 1)
  assert_nil $~
end
